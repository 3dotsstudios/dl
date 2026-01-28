--[[
    PythonInterpreter.lua
    =====================
    A safe Python-like interpreter written in Luau for Roblox.

    This module simulates Python execution WITHOUT actually running Python.
    It parses Python-like code, validates syntax, manages variables and scope,
    and executes whitelisted commands that map to game actions.

    SECURITY: Only whitelisted commands can execute. All code is sandboxed.

    Location: ReplicatedStorage/Modules/PythonInterpreter.lua
]]

local PythonInterpreter = {}
PythonInterpreter.__index = PythonInterpreter

-- Import dependencies (will be set up when module loads)
local CommandHandler = nil

--============================================================================
-- CONSTANTS & CONFIGURATION
--============================================================================

local KEYWORDS = {
    "and", "as", "assert", "async", "await", "break", "class", "continue",
    "def", "del", "elif", "else", "except", "finally", "for", "from",
    "global", "if", "import", "in", "is", "lambda", "nonlocal", "not",
    "or", "pass", "raise", "return", "try", "while", "with", "yield",
    "True", "False", "None"
}

local OPERATORS = {
    "+", "-", "*", "/", "//", "%", "**",  -- Arithmetic
    "==", "!=", "<", ">", "<=", ">=",     -- Comparison
    "=", "+=", "-=", "*=", "/=",          -- Assignment
    "and", "or", "not",                    -- Logical
}

local INDENT_SIZE = 4  -- Standard Python indentation

--============================================================================
-- ERROR TYPES (Python-style errors)
--============================================================================

local ErrorTypes = {
    SyntaxError = "SyntaxError",
    IndentationError = "IndentationError",
    NameError = "NameError",
    TypeError = "TypeError",
    ValueError = "ValueError",
    RuntimeError = "RuntimeError",
    ZeroDivisionError = "ZeroDivisionError",
}

--============================================================================
-- TOKEN TYPES
--============================================================================

local TokenType = {
    NUMBER = "NUMBER",
    STRING = "STRING",
    IDENTIFIER = "IDENTIFIER",
    KEYWORD = "KEYWORD",
    OPERATOR = "OPERATOR",
    LPAREN = "LPAREN",
    RPAREN = "RPAREN",
    LBRACKET = "LBRACKET",
    RBRACKET = "RBRACKET",
    COMMA = "COMMA",
    COLON = "COLON",
    NEWLINE = "NEWLINE",
    INDENT = "INDENT",
    DEDENT = "DEDENT",
    EOF = "EOF",
    COMMENT = "COMMENT",
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

local function isKeyword(word)
    for _, kw in ipairs(KEYWORDS) do
        if kw == word then
            return true
        end
    end
    return false
end

local function isDigit(char)
    return char and char:match("%d") ~= nil
end

local function isAlpha(char)
    return char and char:match("[%a_]") ~= nil
end

local function isAlphaNumeric(char)
    return char and char:match("[%w_]") ~= nil
end

local function trim(str)
    return str:match("^%s*(.-)%s*$")
end

local function countLeadingSpaces(line)
    local count = 0
    for i = 1, #line do
        local char = line:sub(i, i)
        if char == " " then
            count = count + 1
        elseif char == "\t" then
            count = count + INDENT_SIZE
        else
            break
        end
    end
    return count
end

--============================================================================
-- LEXER (Tokenizer)
--============================================================================

local Lexer = {}
Lexer.__index = Lexer

function Lexer.new(source)
    local self = setmetatable({}, Lexer)
    self.source = source
    self.pos = 1
    self.line = 1
    self.column = 1
    self.tokens = {}
    self.indentStack = {0}  -- Track indentation levels
    return self
end

function Lexer:peek(offset)
    offset = offset or 0
    local pos = self.pos + offset
    if pos <= #self.source then
        return self.source:sub(pos, pos)
    end
    return nil
end

function Lexer:advance()
    local char = self:peek()
    self.pos = self.pos + 1
    if char == "\n" then
        self.line = self.line + 1
        self.column = 1
    else
        self.column = self.column + 1
    end
    return char
end

function Lexer:addToken(tokenType, value, line, column)
    table.insert(self.tokens, {
        type = tokenType,
        value = value,
        line = line or self.line,
        column = column or self.column,
    })
end

function Lexer:skipWhitespace()
    while self:peek() and self:peek():match("[ \t]") and self:peek() ~= "\n" do
        self:advance()
    end
end

function Lexer:readNumber()
    local start = self.pos
    local hasDecimal = false

    while isDigit(self:peek()) or (self:peek() == "." and not hasDecimal) do
        if self:peek() == "." then
            hasDecimal = true
        end
        self:advance()
    end

    local numStr = self.source:sub(start, self.pos - 1)
    return tonumber(numStr)
end

function Lexer:readString(quote)
    self:advance()  -- Skip opening quote
    local start = self.pos
    local escaped = false

    while self:peek() do
        local char = self:peek()

        if escaped then
            escaped = false
            self:advance()
        elseif char == "\\" then
            escaped = true
            self:advance()
        elseif char == quote then
            break
        elseif char == "\n" then
            -- Unterminated string
            return nil, "Unterminated string"
        else
            self:advance()
        end
    end

    local str = self.source:sub(start, self.pos - 1)
    self:advance()  -- Skip closing quote

    -- Process escape sequences
    str = str:gsub("\\n", "\n")
    str = str:gsub("\\t", "\t")
    str = str:gsub("\\\\", "\\")
    str = str:gsub("\\'", "'")
    str = str:gsub('\\"', '"')

    return str
end

function Lexer:readIdentifier()
    local start = self.pos

    while isAlphaNumeric(self:peek()) do
        self:advance()
    end

    return self.source:sub(start, self.pos - 1)
end

function Lexer:readComment()
    local start = self.pos
    while self:peek() and self:peek() ~= "\n" do
        self:advance()
    end
    return self.source:sub(start, self.pos - 1)
end

function Lexer:handleIndentation(lineStart)
    local spaces = countLeadingSpaces(self.source:sub(lineStart))
    local currentIndent = self.indentStack[#self.indentStack]

    if spaces > currentIndent then
        -- Check for valid indentation increase
        if spaces % INDENT_SIZE ~= 0 and spaces ~= currentIndent + INDENT_SIZE then
            return false, "IndentationError: unexpected indent"
        end
        table.insert(self.indentStack, spaces)
        self:addToken(TokenType.INDENT, spaces)
    elseif spaces < currentIndent then
        -- Dedent - may need multiple DEDENT tokens
        while #self.indentStack > 1 and self.indentStack[#self.indentStack] > spaces do
            table.remove(self.indentStack)
            self:addToken(TokenType.DEDENT, spaces)
        end

        -- Check for valid dedent
        if self.indentStack[#self.indentStack] ~= spaces then
            return false, "IndentationError: unindent does not match any outer indentation level"
        end
    end

    return true
end

function Lexer:tokenize()
    local atLineStart = true
    local lineStart = 1

    while self.pos <= #self.source do
        local char = self:peek()

        -- Handle line starts and indentation
        if atLineStart then
            lineStart = self.pos

            -- Skip empty lines and comment-only lines
            local restOfLine = self.source:sub(self.pos):match("^([^\n]*)")
            local trimmedLine = trim(restOfLine)

            if trimmedLine == "" or trimmedLine:sub(1, 1) == "#" then
                -- Skip to end of line
                while self:peek() and self:peek() ~= "\n" do
                    self:advance()
                end
                if self:peek() == "\n" then
                    self:advance()
                end
                atLineStart = true
                continue
            end

            -- Handle indentation
            local success, err = self:handleIndentation(lineStart)
            if not success then
                return nil, err
            end

            -- Skip the whitespace we just counted
            while self:peek() and self:peek():match("[ \t]") do
                self:advance()
            end

            atLineStart = false
            char = self:peek()
        end

        if not char then
            break
        end

        -- Newline
        if char == "\n" then
            self:addToken(TokenType.NEWLINE, "\n")
            self:advance()
            atLineStart = true

        -- Whitespace (not at line start)
        elseif char:match("[ \t]") then
            self:skipWhitespace()

        -- Comment
        elseif char == "#" then
            self:advance()
            local comment = self:readComment()
            self:addToken(TokenType.COMMENT, comment)

        -- String
        elseif char == '"' or char == "'" then
            local str, err = self:readString(char)
            if err then
                return nil, "SyntaxError: " .. err .. " at line " .. self.line
            end
            self:addToken(TokenType.STRING, str)

        -- Number
        elseif isDigit(char) then
            local num = self:readNumber()
            self:addToken(TokenType.NUMBER, num)

        -- Identifier or Keyword
        elseif isAlpha(char) then
            local ident = self:readIdentifier()
            if isKeyword(ident) then
                self:addToken(TokenType.KEYWORD, ident)
            else
                self:addToken(TokenType.IDENTIFIER, ident)
            end

        -- Operators and punctuation
        elseif char == "(" then
            self:addToken(TokenType.LPAREN, "(")
            self:advance()
        elseif char == ")" then
            self:addToken(TokenType.RPAREN, ")")
            self:advance()
        elseif char == "[" then
            self:addToken(TokenType.LBRACKET, "[")
            self:advance()
        elseif char == "]" then
            self:addToken(TokenType.RBRACKET, "]")
            self:advance()
        elseif char == "," then
            self:addToken(TokenType.COMMA, ",")
            self:advance()
        elseif char == ":" then
            self:addToken(TokenType.COLON, ":")
            self:advance()

        -- Multi-character operators
        elseif char == "=" then
            self:advance()
            if self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "==")
            else
                self:addToken(TokenType.OPERATOR, "=")
            end
        elseif char == "!" then
            self:advance()
            if self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "!=")
            else
                return nil, "SyntaxError: invalid character '!' at line " .. self.line
            end
        elseif char == "<" then
            self:advance()
            if self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "<=")
            else
                self:addToken(TokenType.OPERATOR, "<")
            end
        elseif char == ">" then
            self:advance()
            if self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, ">=")
            else
                self:addToken(TokenType.OPERATOR, ">")
            end
        elseif char == "+" then
            self:advance()
            if self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "+=")
            else
                self:addToken(TokenType.OPERATOR, "+")
            end
        elseif char == "-" then
            self:advance()
            if self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "-=")
            else
                self:addToken(TokenType.OPERATOR, "-")
            end
        elseif char == "*" then
            self:advance()
            if self:peek() == "*" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "**")
            elseif self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "*=")
            else
                self:addToken(TokenType.OPERATOR, "*")
            end
        elseif char == "/" then
            self:advance()
            if self:peek() == "/" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "//")
            elseif self:peek() == "=" then
                self:advance()
                self:addToken(TokenType.OPERATOR, "/=")
            else
                self:addToken(TokenType.OPERATOR, "/")
            end
        elseif char == "%" then
            self:advance()
            self:addToken(TokenType.OPERATOR, "%")

        else
            return nil, "SyntaxError: invalid character '" .. char .. "' at line " .. self.line
        end
    end

    -- Add remaining DEDENT tokens
    while #self.indentStack > 1 do
        table.remove(self.indentStack)
        self:addToken(TokenType.DEDENT, 0)
    end

    self:addToken(TokenType.EOF, nil)
    return self.tokens
end

--============================================================================
-- ABSTRACT SYNTAX TREE (AST) NODE TYPES
--============================================================================

local ASTNode = {
    -- Statements
    PROGRAM = "PROGRAM",
    ASSIGNMENT = "ASSIGNMENT",
    AUGMENTED_ASSIGNMENT = "AUGMENTED_ASSIGNMENT",
    FUNCTION_CALL = "FUNCTION_CALL",
    IF_STATEMENT = "IF_STATEMENT",
    FOR_LOOP = "FOR_LOOP",
    WHILE_LOOP = "WHILE_LOOP",
    FUNCTION_DEF = "FUNCTION_DEF",
    RETURN_STATEMENT = "RETURN_STATEMENT",
    BREAK_STATEMENT = "BREAK_STATEMENT",
    CONTINUE_STATEMENT = "CONTINUE_STATEMENT",
    PASS_STATEMENT = "PASS_STATEMENT",

    -- Expressions
    BINARY_OP = "BINARY_OP",
    UNARY_OP = "UNARY_OP",
    NUMBER_LITERAL = "NUMBER_LITERAL",
    STRING_LITERAL = "STRING_LITERAL",
    BOOLEAN_LITERAL = "BOOLEAN_LITERAL",
    NONE_LITERAL = "NONE_LITERAL",
    IDENTIFIER = "IDENTIFIER",
    LIST_LITERAL = "LIST_LITERAL",
    INDEX_ACCESS = "INDEX_ACCESS",
    COMPARISON = "COMPARISON",
}

--============================================================================
-- PARSER
--============================================================================

local Parser = {}
Parser.__index = Parser

function Parser.new(tokens)
    local self = setmetatable({}, Parser)
    self.tokens = tokens
    self.pos = 1
    self.errors = {}
    return self
end

function Parser:peek(offset)
    offset = offset or 0
    local pos = self.pos + offset
    if pos <= #self.tokens then
        return self.tokens[pos]
    end
    return {type = TokenType.EOF, value = nil}
end

function Parser:current()
    return self:peek(0)
end

function Parser:advance()
    local token = self:current()
    self.pos = self.pos + 1
    return token
end

function Parser:expect(tokenType, errorMsg)
    local token = self:current()
    if token.type ~= tokenType then
        local msg = errorMsg or ("Expected " .. tokenType .. " but got " .. token.type)
        table.insert(self.errors, {
            type = ErrorTypes.SyntaxError,
            message = msg,
            line = token.line,
            column = token.column,
        })
        return nil
    end
    return self:advance()
end

function Parser:match(tokenType, value)
    local token = self:current()
    if token.type == tokenType and (value == nil or token.value == value) then
        return self:advance()
    end
    return nil
end

function Parser:skipNewlines()
    while self:current().type == TokenType.NEWLINE do
        self:advance()
    end
end

function Parser:parse()
    local statements = {}

    self:skipNewlines()

    while self:current().type ~= TokenType.EOF do
        local stmt = self:parseStatement()
        if stmt then
            table.insert(statements, stmt)
        end
        self:skipNewlines()
    end

    if #self.errors > 0 then
        return nil, self.errors
    end

    return {
        type = ASTNode.PROGRAM,
        body = statements,
    }
end

function Parser:parseStatement()
    local token = self:current()

    -- Skip comments
    while token.type == TokenType.COMMENT do
        self:advance()
        self:skipNewlines()
        token = self:current()
    end

    if token.type == TokenType.KEYWORD then
        if token.value == "if" then
            return self:parseIfStatement()
        elseif token.value == "for" then
            return self:parseForLoop()
        elseif token.value == "while" then
            return self:parseWhileLoop()
        elseif token.value == "def" then
            return self:parseFunctionDef()
        elseif token.value == "return" then
            return self:parseReturnStatement()
        elseif token.value == "break" then
            self:advance()
            return {type = ASTNode.BREAK_STATEMENT, line = token.line}
        elseif token.value == "continue" then
            self:advance()
            return {type = ASTNode.CONTINUE_STATEMENT, line = token.line}
        elseif token.value == "pass" then
            self:advance()
            return {type = ASTNode.PASS_STATEMENT, line = token.line}
        end
    end

    if token.type == TokenType.IDENTIFIER then
        return self:parseAssignmentOrExpression()
    end

    -- Unknown statement - try parsing as expression
    local expr = self:parseExpression()
    if expr then
        return expr
    end

    -- Skip unknown tokens
    self:advance()
    return nil
end

function Parser:parseAssignmentOrExpression()
    local startPos = self.pos
    local identifier = self:advance()  -- Get the identifier

    local token = self:current()

    -- Check for assignment
    if token.type == TokenType.OPERATOR and token.value == "=" then
        self:advance()  -- Skip =
        local value = self:parseExpression()
        return {
            type = ASTNode.ASSIGNMENT,
            name = identifier.value,
            value = value,
            line = identifier.line,
        }
    end

    -- Check for augmented assignment (+=, -=, etc.)
    if token.type == TokenType.OPERATOR and (token.value == "+=" or token.value == "-=" or token.value == "*=" or token.value == "/=") then
        local op = self:advance().value
        local value = self:parseExpression()
        return {
            type = ASTNode.AUGMENTED_ASSIGNMENT,
            name = identifier.value,
            operator = op,
            value = value,
            line = identifier.line,
        }
    end

    -- Check for function call
    if token.type == TokenType.LPAREN then
        self.pos = startPos  -- Reset position
        return self:parseFunctionCall()
    end

    -- Check for index access followed by assignment
    if token.type == TokenType.LBRACKET then
        self.pos = startPos
        local expr = self:parseExpression()

        -- Check if this is an indexed assignment
        if self:current().type == TokenType.OPERATOR and self:current().value == "=" then
            self:advance()  -- Skip =
            local value = self:parseExpression()
            return {
                type = ASTNode.ASSIGNMENT,
                target = expr,
                value = value,
                line = identifier.line,
            }
        end

        return expr
    end

    -- Otherwise, reset and parse as expression
    self.pos = startPos
    return self:parseExpression()
end

function Parser:parseFunctionCall()
    local nameToken = self:expect(TokenType.IDENTIFIER, "Expected function name")
    if not nameToken then return nil end

    self:expect(TokenType.LPAREN, "Expected '(' after function name")

    local args = {}

    if self:current().type ~= TokenType.RPAREN then
        repeat
            local arg = self:parseExpression()
            if arg then
                table.insert(args, arg)
            end
        until not self:match(TokenType.COMMA)
    end

    self:expect(TokenType.RPAREN, "Expected ')' after arguments")

    return {
        type = ASTNode.FUNCTION_CALL,
        name = nameToken.value,
        arguments = args,
        line = nameToken.line,
    }
end

function Parser:parseIfStatement()
    local ifToken = self:advance()  -- Skip 'if'

    local condition = self:parseExpression()
    self:expect(TokenType.COLON, "Expected ':' after if condition")
    self:skipNewlines()

    local body = self:parseBlock()
    local elseBody = nil
    local elifClauses = {}

    -- Check for elif/else
    self:skipNewlines()
    while self:current().type == TokenType.KEYWORD and self:current().value == "elif" do
        self:advance()  -- Skip 'elif'
        local elifCondition = self:parseExpression()
        self:expect(TokenType.COLON, "Expected ':' after elif condition")
        self:skipNewlines()
        local elifBody = self:parseBlock()
        table.insert(elifClauses, {condition = elifCondition, body = elifBody})
        self:skipNewlines()
    end

    if self:current().type == TokenType.KEYWORD and self:current().value == "else" then
        self:advance()  -- Skip 'else'
        self:expect(TokenType.COLON, "Expected ':' after else")
        self:skipNewlines()
        elseBody = self:parseBlock()
    end

    return {
        type = ASTNode.IF_STATEMENT,
        condition = condition,
        body = body,
        elifClauses = elifClauses,
        elseBody = elseBody,
        line = ifToken.line,
    }
end

function Parser:parseForLoop()
    local forToken = self:advance()  -- Skip 'for'

    local varToken = self:expect(TokenType.IDENTIFIER, "Expected variable name after 'for'")
    if not varToken then return nil end

    self:expect(TokenType.KEYWORD, "Expected 'in' after variable name")  -- Expect 'in'

    local iterable = self:parseExpression()
    self:expect(TokenType.COLON, "Expected ':' after for loop header")
    self:skipNewlines()

    local body = self:parseBlock()

    return {
        type = ASTNode.FOR_LOOP,
        variable = varToken.value,
        iterable = iterable,
        body = body,
        line = forToken.line,
    }
end

function Parser:parseWhileLoop()
    local whileToken = self:advance()  -- Skip 'while'

    local condition = self:parseExpression()
    self:expect(TokenType.COLON, "Expected ':' after while condition")
    self:skipNewlines()

    local body = self:parseBlock()

    return {
        type = ASTNode.WHILE_LOOP,
        condition = condition,
        body = body,
        line = whileToken.line,
    }
end

function Parser:parseFunctionDef()
    local defToken = self:advance()  -- Skip 'def'

    local nameToken = self:expect(TokenType.IDENTIFIER, "Expected function name")
    if not nameToken then return nil end

    self:expect(TokenType.LPAREN, "Expected '(' after function name")

    local params = {}
    if self:current().type ~= TokenType.RPAREN then
        repeat
            local param = self:expect(TokenType.IDENTIFIER, "Expected parameter name")
            if param then
                table.insert(params, param.value)
            end
        until not self:match(TokenType.COMMA)
    end

    self:expect(TokenType.RPAREN, "Expected ')' after parameters")
    self:expect(TokenType.COLON, "Expected ':' after function signature")
    self:skipNewlines()

    local body = self:parseBlock()

    return {
        type = ASTNode.FUNCTION_DEF,
        name = nameToken.value,
        parameters = params,
        body = body,
        line = defToken.line,
    }
end

function Parser:parseReturnStatement()
    local returnToken = self:advance()  -- Skip 'return'

    local value = nil
    if self:current().type ~= TokenType.NEWLINE and self:current().type ~= TokenType.EOF then
        value = self:parseExpression()
    end

    return {
        type = ASTNode.RETURN_STATEMENT,
        value = value,
        line = returnToken.line,
    }
end

function Parser:parseBlock()
    local statements = {}

    if self:current().type ~= TokenType.INDENT then
        -- Single-line block (not indented)
        local stmt = self:parseStatement()
        if stmt then
            table.insert(statements, stmt)
        end
        return statements
    end

    self:advance()  -- Skip INDENT

    while self:current().type ~= TokenType.DEDENT and self:current().type ~= TokenType.EOF do
        self:skipNewlines()
        if self:current().type == TokenType.DEDENT or self:current().type == TokenType.EOF then
            break
        end
        local stmt = self:parseStatement()
        if stmt then
            table.insert(statements, stmt)
        end
        self:skipNewlines()
    end

    if self:current().type == TokenType.DEDENT then
        self:advance()  -- Skip DEDENT
    end

    return statements
end

function Parser:parseExpression()
    return self:parseOr()
end

function Parser:parseOr()
    local left = self:parseAnd()

    while self:current().type == TokenType.KEYWORD and self:current().value == "or" do
        local op = self:advance().value
        local right = self:parseAnd()
        left = {
            type = ASTNode.BINARY_OP,
            operator = op,
            left = left,
            right = right,
        }
    end

    return left
end

function Parser:parseAnd()
    local left = self:parseNot()

    while self:current().type == TokenType.KEYWORD and self:current().value == "and" do
        local op = self:advance().value
        local right = self:parseNot()
        left = {
            type = ASTNode.BINARY_OP,
            operator = op,
            left = left,
            right = right,
        }
    end

    return left
end

function Parser:parseNot()
    if self:current().type == TokenType.KEYWORD and self:current().value == "not" then
        self:advance()
        local operand = self:parseNot()
        return {
            type = ASTNode.UNARY_OP,
            operator = "not",
            operand = operand,
        }
    end

    return self:parseComparison()
end

function Parser:parseComparison()
    local left = self:parseAddSub()

    local comparisonOps = {"==", "!=", "<", ">", "<=", ">="}

    while self:current().type == TokenType.OPERATOR then
        local found = false
        for _, op in ipairs(comparisonOps) do
            if self:current().value == op then
                found = true
                break
            end
        end

        if not found then break end

        local op = self:advance().value
        local right = self:parseAddSub()
        left = {
            type = ASTNode.COMPARISON,
            operator = op,
            left = left,
            right = right,
        }
    end

    -- Handle 'in' keyword for membership testing
    if self:current().type == TokenType.KEYWORD and self:current().value == "in" then
        self:advance()
        local right = self:parseAddSub()
        left = {
            type = ASTNode.BINARY_OP,
            operator = "in",
            left = left,
            right = right,
        }
    end

    return left
end

function Parser:parseAddSub()
    local left = self:parseMulDiv()

    while self:current().type == TokenType.OPERATOR and
          (self:current().value == "+" or self:current().value == "-") do
        local op = self:advance().value
        local right = self:parseMulDiv()
        left = {
            type = ASTNode.BINARY_OP,
            operator = op,
            left = left,
            right = right,
        }
    end

    return left
end

function Parser:parseMulDiv()
    local left = self:parsePower()

    while self:current().type == TokenType.OPERATOR and
          (self:current().value == "*" or self:current().value == "/" or
           self:current().value == "//" or self:current().value == "%") do
        local op = self:advance().value
        local right = self:parsePower()
        left = {
            type = ASTNode.BINARY_OP,
            operator = op,
            left = left,
            right = right,
        }
    end

    return left
end

function Parser:parsePower()
    local left = self:parseUnary()

    if self:current().type == TokenType.OPERATOR and self:current().value == "**" then
        local op = self:advance().value
        local right = self:parsePower()  -- Right associative
        left = {
            type = ASTNode.BINARY_OP,
            operator = op,
            left = left,
            right = right,
        }
    end

    return left
end

function Parser:parseUnary()
    if self:current().type == TokenType.OPERATOR and self:current().value == "-" then
        self:advance()
        local operand = self:parseUnary()
        return {
            type = ASTNode.UNARY_OP,
            operator = "-",
            operand = operand,
        }
    end

    return self:parsePostfix()
end

function Parser:parsePostfix()
    local expr = self:parsePrimary()

    while true do
        if self:current().type == TokenType.LPAREN then
            -- Function call
            self:advance()
            local args = {}

            if self:current().type ~= TokenType.RPAREN then
                repeat
                    local arg = self:parseExpression()
                    if arg then
                        table.insert(args, arg)
                    end
                until not self:match(TokenType.COMMA)
            end

            self:expect(TokenType.RPAREN, "Expected ')' after arguments")

            expr = {
                type = ASTNode.FUNCTION_CALL,
                name = expr.name or expr,
                arguments = args,
                callee = expr,
            }
        elseif self:current().type == TokenType.LBRACKET then
            -- Index access
            self:advance()
            local index = self:parseExpression()
            self:expect(TokenType.RBRACKET, "Expected ']' after index")

            expr = {
                type = ASTNode.INDEX_ACCESS,
                object = expr,
                index = index,
            }
        else
            break
        end
    end

    return expr
end

function Parser:parsePrimary()
    local token = self:current()

    -- Number literal
    if token.type == TokenType.NUMBER then
        self:advance()
        return {
            type = ASTNode.NUMBER_LITERAL,
            value = token.value,
        }
    end

    -- String literal
    if token.type == TokenType.STRING then
        self:advance()
        return {
            type = ASTNode.STRING_LITERAL,
            value = token.value,
        }
    end

    -- Boolean and None literals
    if token.type == TokenType.KEYWORD then
        if token.value == "True" then
            self:advance()
            return {type = ASTNode.BOOLEAN_LITERAL, value = true}
        elseif token.value == "False" then
            self:advance()
            return {type = ASTNode.BOOLEAN_LITERAL, value = false}
        elseif token.value == "None" then
            self:advance()
            return {type = ASTNode.NONE_LITERAL, value = nil}
        end
    end

    -- Identifier
    if token.type == TokenType.IDENTIFIER then
        self:advance()
        return {
            type = ASTNode.IDENTIFIER,
            name = token.value,
            line = token.line,
        }
    end

    -- Parenthesized expression
    if token.type == TokenType.LPAREN then
        self:advance()
        local expr = self:parseExpression()
        self:expect(TokenType.RPAREN, "Expected ')' after expression")
        return expr
    end

    -- List literal
    if token.type == TokenType.LBRACKET then
        self:advance()
        local elements = {}

        if self:current().type ~= TokenType.RBRACKET then
            repeat
                local elem = self:parseExpression()
                if elem then
                    table.insert(elements, elem)
                end
            until not self:match(TokenType.COMMA)
        end

        self:expect(TokenType.RBRACKET, "Expected ']' after list elements")

        return {
            type = ASTNode.LIST_LITERAL,
            elements = elements,
        }
    end

    -- Unknown token
    table.insert(self.errors, {
        type = ErrorTypes.SyntaxError,
        message = "Unexpected token: " .. tostring(token.value),
        line = token.line,
        column = token.column,
    })
    self:advance()
    return nil
end

--============================================================================
-- INTERPRETER (Executor)
--============================================================================

function PythonInterpreter.new()
    local self = setmetatable({}, PythonInterpreter)

    -- Global state
    self.variables = {}        -- Variable storage
    self.functions = {}        -- User-defined functions
    self.callStack = {}        -- For function calls
    self.output = {}           -- Console output
    self.commandQueue = {}     -- Commands to execute in game
    self.currentLine = 0       -- For debugging/highlighting
    self.errors = {}           -- Runtime errors
    self.isRunning = false     -- Execution state
    self.breakFlag = false     -- For break statements
    self.continueFlag = false  -- For continue statements
    self.returnValue = nil     -- For return statements

    -- Configuration
    self.maxIterations = 1000  -- Prevent infinite loops
    self.maxCallDepth = 100    -- Prevent stack overflow
    self.executionDelay = 0.1  -- Delay between commands (seconds)

    -- Allowed command whitelist (initialized empty, set by stage)
    self.allowedCommands = {}

    -- Built-in functions
    self:registerBuiltins()

    return self
end

function PythonInterpreter:registerBuiltins()
    -- Built-in functions that are always available
    self.builtins = {
        -- print function
        print = function(...)
            local args = {...}
            local output = ""
            for i, arg in ipairs(args) do
                if i > 1 then output = output .. " " end
                output = output .. self:valueToString(arg)
            end
            table.insert(self.output, output)
            return nil
        end,

        -- len function
        len = function(value)
            if type(value) == "table" then
                return #value
            elseif type(value) == "string" then
                return #value
            else
                error({type = ErrorTypes.TypeError, message = "object has no len()"})
            end
        end,

        -- range function
        range = function(startOrStop, stop, step)
            local result = {}
            local rangeStart, rangeStop, rangeStep

            if stop == nil then
                rangeStart = 0
                rangeStop = startOrStop
                rangeStep = 1
            else
                rangeStart = startOrStop
                rangeStop = stop
                rangeStep = step or 1
            end

            if rangeStep == 0 then
                error({type = ErrorTypes.ValueError, message = "range() arg 3 must not be zero"})
            end

            if rangeStep > 0 then
                for i = rangeStart, rangeStop - 1, rangeStep do
                    table.insert(result, i)
                end
            else
                for i = rangeStart, rangeStop + 1, rangeStep do
                    table.insert(result, i)
                end
            end

            return result
        end,

        -- int function
        int = function(value)
            local num = tonumber(value)
            if num == nil then
                error({type = ErrorTypes.ValueError, message = "invalid literal for int()"})
            end
            return math.floor(num)
        end,

        -- str function
        str = function(value)
            return self:valueToString(value)
        end,

        -- abs function
        abs = function(value)
            if type(value) ~= "number" then
                error({type = ErrorTypes.TypeError, message = "abs() argument must be a number"})
            end
            return math.abs(value)
        end,

        -- min function
        min = function(...)
            local args = {...}
            if #args == 1 and type(args[1]) == "table" then
                args = args[1]
            end
            if #args == 0 then
                error({type = ErrorTypes.ValueError, message = "min() arg is an empty sequence"})
            end
            local minVal = args[1]
            for i = 2, #args do
                if args[i] < minVal then
                    minVal = args[i]
                end
            end
            return minVal
        end,

        -- max function
        max = function(...)
            local args = {...}
            if #args == 1 and type(args[1]) == "table" then
                args = args[1]
            end
            if #args == 0 then
                error({type = ErrorTypes.ValueError, message = "max() arg is an empty sequence"})
            end
            local maxVal = args[1]
            for i = 2, #args do
                if args[i] > maxVal then
                    maxVal = args[i]
                end
            end
            return maxVal
        end,

        -- type function (returns string representation)
        type = function(value)
            local t = type(value)
            if t == "table" then
                return "<class 'list'>"
            elseif t == "number" then
                if value == math.floor(value) then
                    return "<class 'int'>"
                else
                    return "<class 'float'>"
                end
            elseif t == "string" then
                return "<class 'str'>"
            elseif t == "boolean" then
                return "<class 'bool'>"
            elseif t == "nil" then
                return "<class 'NoneType'>"
            end
            return "<class '" .. t .. "'>"
        end,
    }
end

function PythonInterpreter:valueToString(value)
    if value == nil then
        return "None"
    elseif type(value) == "boolean" then
        return value and "True" or "False"
    elseif type(value) == "table" then
        local parts = {}
        for _, v in ipairs(value) do
            table.insert(parts, self:valueToString(v))
        end
        return "[" .. table.concat(parts, ", ") .. "]"
    elseif type(value) == "string" then
        return value  -- Don't add quotes for print output
    else
        return tostring(value)
    end
end

function PythonInterpreter:setAllowedCommands(commands)
    self.allowedCommands = {}
    for _, cmd in ipairs(commands) do
        self.allowedCommands[cmd] = true
    end
end

function PythonInterpreter:reset()
    self.variables = {}
    self.functions = {}
    self.callStack = {}
    self.output = {}
    self.commandQueue = {}
    self.currentLine = 0
    self.errors = {}
    self.isRunning = false
    self.breakFlag = false
    self.continueFlag = false
    self.returnValue = nil
end

function PythonInterpreter:execute(code)
    self:reset()
    self.isRunning = true

    -- Lexical analysis
    local lexer = Lexer.new(code)
    local tokens, lexError = lexer:tokenize()

    if lexError then
        table.insert(self.errors, {
            type = ErrorTypes.SyntaxError,
            message = lexError,
            line = lexer.line,
        })
        self.isRunning = false
        return false, self.errors
    end

    -- Parsing
    local parser = Parser.new(tokens)
    local ast, parseErrors = parser:parse()

    if parseErrors then
        for _, err in ipairs(parseErrors) do
            table.insert(self.errors, err)
        end
        self.isRunning = false
        return false, self.errors
    end

    -- Execution
    local success, err = pcall(function()
        self:executeProgram(ast)
    end)

    if not success then
        if type(err) == "table" then
            table.insert(self.errors, err)
        else
            table.insert(self.errors, {
                type = ErrorTypes.RuntimeError,
                message = tostring(err),
            })
        end
        self.isRunning = false
        return false, self.errors
    end

    self.isRunning = false
    return true, self.commandQueue, self.output
end

function PythonInterpreter:executeProgram(ast)
    if ast.type ~= ASTNode.PROGRAM then
        error({type = ErrorTypes.RuntimeError, message = "Invalid program"})
    end

    for _, statement in ipairs(ast.body) do
        self:executeStatement(statement)

        if self.breakFlag or self.continueFlag or self.returnValue ~= nil then
            break
        end
    end
end

function PythonInterpreter:executeStatement(stmt)
    if stmt == nil then return end

    self.currentLine = stmt.line or self.currentLine

    if stmt.type == ASTNode.ASSIGNMENT then
        self:executeAssignment(stmt)
    elseif stmt.type == ASTNode.AUGMENTED_ASSIGNMENT then
        self:executeAugmentedAssignment(stmt)
    elseif stmt.type == ASTNode.FUNCTION_CALL then
        self:executeFunctionCall(stmt)
    elseif stmt.type == ASTNode.IF_STATEMENT then
        self:executeIfStatement(stmt)
    elseif stmt.type == ASTNode.FOR_LOOP then
        self:executeForLoop(stmt)
    elseif stmt.type == ASTNode.WHILE_LOOP then
        self:executeWhileLoop(stmt)
    elseif stmt.type == ASTNode.FUNCTION_DEF then
        self:executeFunctionDef(stmt)
    elseif stmt.type == ASTNode.RETURN_STATEMENT then
        self:executeReturnStatement(stmt)
    elseif stmt.type == ASTNode.BREAK_STATEMENT then
        self.breakFlag = true
    elseif stmt.type == ASTNode.CONTINUE_STATEMENT then
        self.continueFlag = true
    elseif stmt.type == ASTNode.PASS_STATEMENT then
        -- Do nothing
    else
        -- Try to evaluate as expression (for side effects)
        self:evaluate(stmt)
    end
end

function PythonInterpreter:executeAssignment(stmt)
    local value = self:evaluate(stmt.value)

    if stmt.target then
        -- Indexed assignment (e.g., list[0] = value)
        local target = stmt.target
        if target.type == ASTNode.INDEX_ACCESS then
            local obj = self:evaluate(target.object)
            local index = self:evaluate(target.index)

            if type(obj) ~= "table" then
                error({type = ErrorTypes.TypeError, message = "object does not support item assignment"})
            end

            -- Python uses 0-based indexing, Lua uses 1-based
            obj[index + 1] = value
        end
    else
        -- Simple variable assignment
        self.variables[stmt.name] = value
    end
end

function PythonInterpreter:executeAugmentedAssignment(stmt)
    local currentValue = self.variables[stmt.name]
    if currentValue == nil then
        error({
            type = ErrorTypes.NameError,
            message = "name '" .. stmt.name .. "' is not defined",
            line = stmt.line,
        })
    end

    local rightValue = self:evaluate(stmt.value)
    local newValue

    if stmt.operator == "+=" then
        if type(currentValue) == "string" or type(rightValue) == "string" then
            newValue = tostring(currentValue) .. tostring(rightValue)
        else
            newValue = currentValue + rightValue
        end
    elseif stmt.operator == "-=" then
        newValue = currentValue - rightValue
    elseif stmt.operator == "*=" then
        if type(currentValue) == "string" and type(rightValue) == "number" then
            newValue = string.rep(currentValue, rightValue)
        else
            newValue = currentValue * rightValue
        end
    elseif stmt.operator == "/=" then
        if rightValue == 0 then
            error({type = ErrorTypes.ZeroDivisionError, message = "division by zero"})
        end
        newValue = currentValue / rightValue
    end

    self.variables[stmt.name] = newValue
end

function PythonInterpreter:executeFunctionCall(stmt)
    local funcName = stmt.name
    if type(funcName) == "table" then
        funcName = funcName.name
    end

    -- Evaluate arguments
    local args = {}
    for _, arg in ipairs(stmt.arguments or {}) do
        table.insert(args, self:evaluate(arg))
    end

    -- Check if it's a game command
    if self.allowedCommands[funcName] then
        -- Queue the command for game execution
        table.insert(self.commandQueue, {
            command = funcName,
            arguments = args,
            line = stmt.line,
        })
        return nil
    end

    -- Check if it's a built-in function
    if self.builtins[funcName] then
        return self.builtins[funcName](table.unpack(args))
    end

    -- Check if it's a user-defined function
    if self.functions[funcName] then
        return self:callUserFunction(funcName, args)
    end

    -- Unknown function
    error({
        type = ErrorTypes.NameError,
        message = "name '" .. funcName .. "' is not defined",
        line = stmt.line,
    })
end

function PythonInterpreter:callUserFunction(funcName, args)
    local func = self.functions[funcName]

    -- Check call depth
    if #self.callStack >= self.maxCallDepth then
        error({type = ErrorTypes.RuntimeError, message = "maximum recursion depth exceeded"})
    end

    -- Save current scope and create new scope
    table.insert(self.callStack, {
        variables = self.variables,
        returnValue = self.returnValue,
    })

    -- Create new scope with parameters
    self.variables = {}
    for i, paramName in ipairs(func.parameters) do
        self.variables[paramName] = args[i]
    end

    -- Copy global variables (simplified scoping)
    local savedVars = self.callStack[#self.callStack].variables
    for name, value in pairs(savedVars) do
        if self.variables[name] == nil then
            self.variables[name] = value
        end
    end

    -- Reset return value
    self.returnValue = nil

    -- Execute function body
    for _, stmt in ipairs(func.body) do
        self:executeStatement(stmt)
        if self.returnValue ~= nil then
            break
        end
    end

    local result = self.returnValue

    -- Restore scope
    local frame = table.remove(self.callStack)
    self.variables = frame.variables
    self.returnValue = frame.returnValue

    return result
end

function PythonInterpreter:executeIfStatement(stmt)
    local condition = self:evaluate(stmt.condition)

    if self:isTruthy(condition) then
        for _, s in ipairs(stmt.body) do
            self:executeStatement(s)
            if self.breakFlag or self.continueFlag or self.returnValue ~= nil then
                return
            end
        end
    else
        -- Check elif clauses
        local handled = false
        for _, elifClause in ipairs(stmt.elifClauses or {}) do
            if self:isTruthy(self:evaluate(elifClause.condition)) then
                for _, s in ipairs(elifClause.body) do
                    self:executeStatement(s)
                    if self.breakFlag or self.continueFlag or self.returnValue ~= nil then
                        return
                    end
                end
                handled = true
                break
            end
        end

        -- Execute else body if no condition was true
        if not handled and stmt.elseBody then
            for _, s in ipairs(stmt.elseBody) do
                self:executeStatement(s)
                if self.breakFlag or self.continueFlag or self.returnValue ~= nil then
                    return
                end
            end
        end
    end
end

function PythonInterpreter:executeForLoop(stmt)
    local iterable = self:evaluate(stmt.iterable)

    if type(iterable) ~= "table" then
        error({type = ErrorTypes.TypeError, message = "'" .. type(iterable) .. "' object is not iterable"})
    end

    local iterations = 0

    for _, value in ipairs(iterable) do
        iterations = iterations + 1
        if iterations > self.maxIterations then
            error({type = ErrorTypes.RuntimeError, message = "maximum iteration limit exceeded"})
        end

        self.variables[stmt.variable] = value

        for _, s in ipairs(stmt.body) do
            self:executeStatement(s)

            if self.continueFlag then
                self.continueFlag = false
                break
            end

            if self.breakFlag or self.returnValue ~= nil then
                break
            end
        end

        if self.breakFlag then
            self.breakFlag = false
            break
        end

        if self.returnValue ~= nil then
            break
        end
    end
end

function PythonInterpreter:executeWhileLoop(stmt)
    local iterations = 0

    while self:isTruthy(self:evaluate(stmt.condition)) do
        iterations = iterations + 1
        if iterations > self.maxIterations then
            error({type = ErrorTypes.RuntimeError, message = "maximum iteration limit exceeded"})
        end

        for _, s in ipairs(stmt.body) do
            self:executeStatement(s)

            if self.continueFlag then
                self.continueFlag = false
                break
            end

            if self.breakFlag or self.returnValue ~= nil then
                break
            end
        end

        if self.breakFlag then
            self.breakFlag = false
            break
        end

        if self.returnValue ~= nil then
            break
        end
    end
end

function PythonInterpreter:executeFunctionDef(stmt)
    self.functions[stmt.name] = {
        parameters = stmt.parameters,
        body = stmt.body,
    }
end

function PythonInterpreter:executeReturnStatement(stmt)
    if stmt.value then
        self.returnValue = self:evaluate(stmt.value)
    else
        self.returnValue = nil  -- Will be set to indicate return was called
    end
    -- Use a special marker to indicate return with nil
    if self.returnValue == nil then
        self.returnValue = {__return_nil = true}
    end
end

function PythonInterpreter:evaluate(expr)
    if expr == nil then return nil end

    if expr.type == ASTNode.NUMBER_LITERAL then
        return expr.value
    elseif expr.type == ASTNode.STRING_LITERAL then
        return expr.value
    elseif expr.type == ASTNode.BOOLEAN_LITERAL then
        return expr.value
    elseif expr.type == ASTNode.NONE_LITERAL then
        return nil
    elseif expr.type == ASTNode.IDENTIFIER then
        return self:lookupVariable(expr.name, expr.line)
    elseif expr.type == ASTNode.LIST_LITERAL then
        local list = {}
        for _, elem in ipairs(expr.elements) do
            table.insert(list, self:evaluate(elem))
        end
        return list
    elseif expr.type == ASTNode.BINARY_OP then
        return self:evaluateBinaryOp(expr)
    elseif expr.type == ASTNode.UNARY_OP then
        return self:evaluateUnaryOp(expr)
    elseif expr.type == ASTNode.COMPARISON then
        return self:evaluateComparison(expr)
    elseif expr.type == ASTNode.FUNCTION_CALL then
        return self:executeFunctionCall(expr)
    elseif expr.type == ASTNode.INDEX_ACCESS then
        return self:evaluateIndexAccess(expr)
    end

    return nil
end

function PythonInterpreter:lookupVariable(name, line)
    if self.variables[name] ~= nil then
        return self.variables[name]
    end

    -- Check if it's a built-in
    if self.builtins[name] then
        return self.builtins[name]
    end

    error({
        type = ErrorTypes.NameError,
        message = "name '" .. name .. "' is not defined",
        line = line,
    })
end

function PythonInterpreter:evaluateBinaryOp(expr)
    local left = self:evaluate(expr.left)

    -- Short-circuit evaluation for 'and' and 'or'
    if expr.operator == "and" then
        if not self:isTruthy(left) then
            return left
        end
        return self:evaluate(expr.right)
    elseif expr.operator == "or" then
        if self:isTruthy(left) then
            return left
        end
        return self:evaluate(expr.right)
    end

    local right = self:evaluate(expr.right)

    -- Arithmetic operators
    if expr.operator == "+" then
        if type(left) == "string" or type(right) == "string" then
            return tostring(left) .. tostring(right)
        elseif type(left) == "table" and type(right) == "table" then
            local result = {}
            for _, v in ipairs(left) do table.insert(result, v) end
            for _, v in ipairs(right) do table.insert(result, v) end
            return result
        end
        return left + right
    elseif expr.operator == "-" then
        return left - right
    elseif expr.operator == "*" then
        if type(left) == "string" and type(right) == "number" then
            return string.rep(left, right)
        elseif type(left) == "number" and type(right) == "string" then
            return string.rep(right, left)
        elseif type(left) == "table" and type(right) == "number" then
            local result = {}
            for _ = 1, right do
                for _, v in ipairs(left) do
                    table.insert(result, v)
                end
            end
            return result
        end
        return left * right
    elseif expr.operator == "/" then
        if right == 0 then
            error({type = ErrorTypes.ZeroDivisionError, message = "division by zero"})
        end
        return left / right
    elseif expr.operator == "//" then
        if right == 0 then
            error({type = ErrorTypes.ZeroDivisionError, message = "integer division or modulo by zero"})
        end
        return math.floor(left / right)
    elseif expr.operator == "%" then
        if right == 0 then
            error({type = ErrorTypes.ZeroDivisionError, message = "integer division or modulo by zero"})
        end
        return left % right
    elseif expr.operator == "**" then
        return left ^ right
    elseif expr.operator == "in" then
        if type(right) == "table" then
            for _, v in ipairs(right) do
                if v == left then return true end
            end
            return false
        elseif type(right) == "string" then
            return string.find(right, left, 1, true) ~= nil
        end
        error({type = ErrorTypes.TypeError, message = "argument of type '" .. type(right) .. "' is not iterable"})
    end

    error({type = ErrorTypes.RuntimeError, message = "Unknown operator: " .. tostring(expr.operator)})
end

function PythonInterpreter:evaluateUnaryOp(expr)
    local operand = self:evaluate(expr.operand)

    if expr.operator == "-" then
        return -operand
    elseif expr.operator == "not" then
        return not self:isTruthy(operand)
    end

    error({type = ErrorTypes.RuntimeError, message = "Unknown unary operator: " .. tostring(expr.operator)})
end

function PythonInterpreter:evaluateComparison(expr)
    local left = self:evaluate(expr.left)
    local right = self:evaluate(expr.right)

    if expr.operator == "==" then
        return left == right
    elseif expr.operator == "!=" then
        return left ~= right
    elseif expr.operator == "<" then
        return left < right
    elseif expr.operator == ">" then
        return left > right
    elseif expr.operator == "<=" then
        return left <= right
    elseif expr.operator == ">=" then
        return left >= right
    end

    error({type = ErrorTypes.RuntimeError, message = "Unknown comparison operator: " .. tostring(expr.operator)})
end

function PythonInterpreter:evaluateIndexAccess(expr)
    local obj = self:evaluate(expr.object)
    local index = self:evaluate(expr.index)

    if type(obj) == "table" then
        -- Python uses 0-based indexing
        local value = obj[index + 1]
        if value == nil then
            error({type = ErrorTypes.IndexError, message = "list index out of range"})
        end
        return value
    elseif type(obj) == "string" then
        -- String indexing
        local char = obj:sub(index + 1, index + 1)
        if char == "" then
            error({type = ErrorTypes.IndexError, message = "string index out of range"})
        end
        return char
    end

    error({type = ErrorTypes.TypeError, message = "'" .. type(obj) .. "' object is not subscriptable"})
end

function PythonInterpreter:isTruthy(value)
    if value == nil or value == false then
        return false
    elseif value == 0 then
        return false
    elseif type(value) == "string" and value == "" then
        return false
    elseif type(value) == "table" and #value == 0 then
        return false
    end
    return true
end

--============================================================================
-- ERROR FORMATTING
--============================================================================

function PythonInterpreter:formatError(err)
    local errType = err.type or "Error"
    local message = err.message or "Unknown error"
    local line = err.line

    if line then
        return string.format("%s (line %d): %s", errType, line, message)
    else
        return string.format("%s: %s", errType, message)
    end
end

function PythonInterpreter:getFormattedErrors()
    local formatted = {}
    for _, err in ipairs(self.errors) do
        table.insert(formatted, self:formatError(err))
    end
    return formatted
end

--============================================================================
-- PUBLIC API
--============================================================================

-- Create a new interpreter instance
function PythonInterpreter.create()
    return PythonInterpreter.new()
end

-- Set the command handler reference (for integration)
function PythonInterpreter:setCommandHandler(handler)
    CommandHandler = handler
end

return PythonInterpreter
