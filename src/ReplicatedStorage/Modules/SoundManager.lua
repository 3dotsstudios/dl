--[[
    SoundManager.lua
    =================
    Manages all game audio: music and sound effects.

    Features:
    - Background music with crossfade
    - Sound effects for actions
    - Volume control
    - Mute functionality

    Location: ReplicatedStorage/Modules/SoundManager.lua
]]

local SoundManager = {}
SoundManager.__index = SoundManager

-- Services
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

--============================================================================
-- SOUND IDs (Replace with actual Roblox sound IDs)
--============================================================================

-- These are placeholder IDs - replace with actual uploaded sounds
local SoundIds = {
    -- Music
    menuMusic = "rbxassetid://1837849285",        -- Calm menu music
    gameplayMusic = "rbxassetid://1837849285",    -- Gameplay music
    successMusic = "rbxassetid://1837849285",     -- Victory jingle

    -- UI Sounds
    buttonClick = "rbxassetid://6895079853",      -- Click
    buttonHover = "rbxassetid://6895079853",      -- Hover
    menuOpen = "rbxassetid://6895079853",         -- Menu open
    menuClose = "rbxassetid://6895079853",        -- Menu close

    -- Gameplay Sounds
    moveForward = "rbxassetid://6895079853",      -- Step sound
    turnSound = "rbxassetid://6895079853",        -- Turn sound
    jumpSound = "rbxassetid://6895079853",        -- Jump sound
    pickupSound = "rbxassetid://6895079853",      -- Pickup item
    dropSound = "rbxassetid://6895079853",        -- Drop item

    -- Code Execution
    codeRun = "rbxassetid://6895079853",          -- Code starts running
    codeSuccess = "rbxassetid://6895079853",      -- Code completed successfully
    codeError = "rbxassetid://6895079853",        -- Syntax/runtime error
    commandExecute = "rbxassetid://6895079853",   -- Each command executes

    -- Progress
    levelComplete = "rbxassetid://6895079853",    -- Level completed
    stageComplete = "rbxassetid://6895079853",    -- Stage completed
    achievement = "rbxassetid://6895079853",      -- Achievement unlocked
    starEarned = "rbxassetid://6895079853",       -- Star earned
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function SoundManager.new()
    local self = setmetatable({}, SoundManager)

    -- Sound containers
    self.musicFolder = nil
    self.sfxFolder = nil

    -- Current state
    self.currentMusic = nil
    self.musicVolume = 0.5
    self.sfxVolume = 0.7
    self.musicEnabled = true
    self.sfxEnabled = true

    -- Sound cache
    self.sounds = {}

    return self
end

--============================================================================
-- INITIALIZATION
--============================================================================

function SoundManager:initialize()
    -- Create sound folders
    self.musicFolder = Instance.new("Folder")
    self.musicFolder.Name = "Music"
    self.musicFolder.Parent = SoundService

    self.sfxFolder = Instance.new("Folder")
    self.sfxFolder.Name = "SFX"
    self.sfxFolder.Parent = SoundService

    -- Pre-load common sounds
    self:preloadSounds()

    return self
end

function SoundManager:preloadSounds()
    -- Pre-create sound instances for frequently used effects
    local commonSounds = {
        "buttonClick",
        "moveForward",
        "turnSound",
        "jumpSound",
        "commandExecute",
        "codeSuccess",
        "codeError",
    }

    for _, soundName in ipairs(commonSounds) do
        self:createSound(soundName, SoundIds[soundName], false)
    end
end

function SoundManager:createSound(name, soundId, isMusic)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = soundId
    sound.Volume = isMusic and self.musicVolume or self.sfxVolume
    sound.Looped = isMusic

    if isMusic then
        sound.Parent = self.musicFolder
    else
        sound.Parent = self.sfxFolder
    end

    self.sounds[name] = sound
    return sound
end

--============================================================================
-- MUSIC CONTROL
--============================================================================

function SoundManager:playMusic(musicName, fadeTime)
    if not self.musicEnabled then return end

    fadeTime = fadeTime or 1

    local soundId = SoundIds[musicName]
    if not soundId then
        warn("[SoundManager] Unknown music:", musicName)
        return
    end

    -- Fade out current music
    if self.currentMusic and self.currentMusic.IsPlaying then
        local oldMusic = self.currentMusic
        TweenService:Create(oldMusic, TweenInfo.new(fadeTime), {
            Volume = 0
        }):Play()

        task.delay(fadeTime, function()
            oldMusic:Stop()
        end)
    end

    -- Create or get music instance
    local music = self.sounds[musicName]
    if not music then
        music = self:createSound(musicName, soundId, true)
    end

    -- Fade in new music
    music.Volume = 0
    music:Play()

    TweenService:Create(music, TweenInfo.new(fadeTime), {
        Volume = self.musicVolume
    }):Play()

    self.currentMusic = music
end

function SoundManager:stopMusic(fadeTime)
    fadeTime = fadeTime or 1

    if self.currentMusic then
        local music = self.currentMusic
        TweenService:Create(music, TweenInfo.new(fadeTime), {
            Volume = 0
        }):Play()

        task.delay(fadeTime, function()
            music:Stop()
        end)

        self.currentMusic = nil
    end
end

function SoundManager:pauseMusic()
    if self.currentMusic then
        self.currentMusic:Pause()
    end
end

function SoundManager:resumeMusic()
    if self.currentMusic and self.musicEnabled then
        self.currentMusic:Resume()
    end
end

--============================================================================
-- SOUND EFFECTS
--============================================================================

function SoundManager:playSound(soundName)
    if not self.sfxEnabled then return end

    local soundId = SoundIds[soundName]
    if not soundId then
        warn("[SoundManager] Unknown sound:", soundName)
        return
    end

    -- Get or create sound
    local sound = self.sounds[soundName]
    if not sound then
        sound = self:createSound(soundName, soundId, false)
    end

    -- Clone for overlapping sounds
    if sound.IsPlaying then
        local clone = sound:Clone()
        clone.Parent = self.sfxFolder
        clone:Play()

        clone.Ended:Connect(function()
            clone:Destroy()
        end)
    else
        sound:Play()
    end
end

-- Convenience methods for common sounds
function SoundManager:playClick()
    self:playSound("buttonClick")
end

function SoundManager:playHover()
    self:playSound("buttonHover")
end

function SoundManager:playMove()
    self:playSound("moveForward")
end

function SoundManager:playTurn()
    self:playSound("turnSound")
end

function SoundManager:playJump()
    self:playSound("jumpSound")
end

function SoundManager:playCodeRun()
    self:playSound("codeRun")
end

function SoundManager:playSuccess()
    self:playSound("codeSuccess")
end

function SoundManager:playError()
    self:playSound("codeError")
end

function SoundManager:playLevelComplete()
    self:playSound("levelComplete")
end

function SoundManager:playAchievement()
    self:playSound("achievement")
end

--============================================================================
-- VOLUME CONTROL
--============================================================================

function SoundManager:setMusicVolume(volume)
    self.musicVolume = math.clamp(volume, 0, 1)

    if self.currentMusic then
        self.currentMusic.Volume = self.musicVolume
    end
end

function SoundManager:setSfxVolume(volume)
    self.sfxVolume = math.clamp(volume, 0, 1)

    for name, sound in pairs(self.sounds) do
        if sound.Parent == self.sfxFolder then
            sound.Volume = self.sfxVolume
        end
    end
end

function SoundManager:setMusicEnabled(enabled)
    self.musicEnabled = enabled

    if not enabled then
        self:stopMusic(0.5)
    end
end

function SoundManager:setSfxEnabled(enabled)
    self.sfxEnabled = enabled
end

function SoundManager:getMusicVolume()
    return self.musicVolume
end

function SoundManager:getSfxVolume()
    return self.sfxVolume
end

function SoundManager:isMusicEnabled()
    return self.musicEnabled
end

function SoundManager:isSfxEnabled()
    return self.sfxEnabled
end

--============================================================================
-- CLEANUP
--============================================================================

function SoundManager:destroy()
    if self.musicFolder then
        self.musicFolder:Destroy()
    end

    if self.sfxFolder then
        self.sfxFolder:Destroy()
    end

    self.sounds = {}
end

--============================================================================
-- PUBLIC API
--============================================================================

function SoundManager.create()
    return SoundManager.new()
end

-- Export sound IDs for external use
SoundManager.SoundIds = SoundIds

return SoundManager
