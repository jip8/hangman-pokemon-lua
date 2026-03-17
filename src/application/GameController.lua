local HangmanGame = require("src.domain.HangmanGame")

local GameController = {}
GameController.__index = GameController

function GameController.new(pokemonRepository, maxAttempts)
  local self = setmetatable({}, GameController)
  self.repository = pokemonRepository
  self.game = HangmanGame.new(maxAttempts or 6)
  self.message = "Pressione F5 para iniciar um novo jogo."
  self.statusLine = ""
  self.score = {
    wins = 0,
    losses = 0,
  }
  return self
end

function GameController:startNewGame()
  local name, err = self.repository:fetchRandomName()

  if not name then
    self.game:clear()
    self.message = "Não foi possível iniciar: " .. err
    self.statusLine = "Pressione F5 para tentar novamente"
    return
  end

  self.game:setSecretWord(name)
  self.message = "Adivinhe o nome do Pokémon!"
  self.statusLine = "Digite letras de A-Z"
end

function GameController:handleGuess(letter)
  local result = self.game:guess(letter)

  if result.type == "repeated" then
    self.message = string.format("A letra %s já foi tentada.", result.letter)
    return
  end

  if result.type == "correct" then
    self.message = string.format("Boa! A letra %s existe.", result.letter)
    return
  end

  if result.type == "wrong" then
    self.message = string.format("A letra %s não existe.", result.letter)
    return
  end

  if result.type == "win" then
    self.score.wins = self.score.wins + 1
    self.message = string.format("Boa! A letra %s fechou a palavra.", result.letter)
    self.statusLine = "Você venceu! Pressione F5 para novo jogo"
    return
  end

  if result.type == "lose" then
    self.score.losses = self.score.losses + 1
    self.message = string.format("A letra %s não existe.", result.letter)
    self.statusLine = string.format("Você perdeu. Era %s. Pressione F5", self.game.secretWord)
  end
end

function GameController:handleKey(key)
  if key == "f5" then
    self:startNewGame()
    return nil
  end

  if key == "escape" then
    return "quit"
  end

  if #key == 1 then
    self:handleGuess(key)
  end

  return nil
end

function GameController:getViewModel()
  return {
    maskedWord = self.game:getMaskedWord(),
    attemptsLeft = self.game.attemptsLeft,
    wrongLetters = self.game:getWrongLetters(),
    message = self.message,
    statusLine = self.statusLine,
    gameOver = self.game.gameOver,
    won = self.game.won,
    score = self.score,
  }
end

return GameController
