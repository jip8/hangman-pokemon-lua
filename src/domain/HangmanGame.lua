local HangmanGame = {}
HangmanGame.__index = HangmanGame

local function normalize(str)
  return string.upper(str or "")
end

local function isGuessableChar(ch)
  return ch:match("%a") ~= nil
end

local function tableContains(tbl, value)
  for _, v in ipairs(tbl) do
    if v == value then
      return true
    end
  end
  return false
end

function HangmanGame.new(maxAttempts)
  local self = setmetatable({}, HangmanGame)
  self.maxAttempts = maxAttempts
  self:clear()
  return self
end

function HangmanGame:clear()
  self.secretWord = ""
  self.guessed = {}
  self.wrongLetters = {}
  self.attemptsLeft = self.maxAttempts
  self.gameOver = true
  self.won = false
end

function HangmanGame:setSecretWord(word)
  self.secretWord = normalize(word)
  self.guessed = {}
  self.wrongLetters = {}
  self.attemptsLeft = self.maxAttempts
  self.gameOver = false
  self.won = false
end

function HangmanGame:canPlay()
  return self.secretWord ~= "" and not self.gameOver
end

function HangmanGame:getMaskedWord()
  if self.secretWord == "" then
    return "-"
  end

  local masked = {}
  for i = 1, #self.secretWord do
    local ch = self.secretWord:sub(i, i)
    if not isGuessableChar(ch) or self.guessed[ch] then
      masked[#masked + 1] = ch
    else
      masked[#masked + 1] = "_"
    end
  end
  return table.concat(masked, " ")
end

function HangmanGame:allLettersGuessed()
  for i = 1, #self.secretWord do
    local ch = self.secretWord:sub(i, i)
    if isGuessableChar(ch) and not self.guessed[ch] then
      return false
    end
  end
  return true
end

function HangmanGame:guess(letter)
  if not self:canPlay() then
    return { type = "ignored" }
  end

  local upper = normalize(letter)
  if not upper:match("^[A-Z]$") then
    return { type = "invalid" }
  end

  if self.guessed[upper] or tableContains(self.wrongLetters, upper) then
    return { type = "repeated", letter = upper }
  end

  if self.secretWord:find(upper, 1, true) then
    self.guessed[upper] = true
    if self:allLettersGuessed() then
      self.gameOver = true
      self.won = true
      return { type = "win", letter = upper }
    end
    return { type = "correct", letter = upper }
  end

  self.wrongLetters[#self.wrongLetters + 1] = upper
  self.attemptsLeft = self.attemptsLeft - 1

  if self.attemptsLeft <= 0 then
    self.gameOver = true
    self.won = false
    return { type = "lose", letter = upper }
  end

  return { type = "wrong", letter = upper }
end

function HangmanGame:getWrongLetters()
  return self.wrongLetters
end

return HangmanGame
