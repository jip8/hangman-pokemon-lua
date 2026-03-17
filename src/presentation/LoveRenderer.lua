local LoveRenderer = {}
LoveRenderer.__index = LoveRenderer

local palette = {
  skyTop = { 0.20, 0.45, 0.95 },
  skyBottom = { 0.96, 0.98, 1.00 },
  panel = { 1.0, 1.0, 1.0, 0.92 },
  title = { 0.08, 0.18, 0.42 },
  subtitle = { 0.25, 0.30, 0.43 },
  success = { 0.15, 0.62, 0.27 },
  danger = { 0.85, 0.23, 0.22 },
  accent = { 1.00, 0.80, 0.06 },
  text = { 0.11, 0.15, 0.24 },
}

function LoveRenderer.new()
  local self = setmetatable({}, LoveRenderer)
  self.fonts = {}
  return self
end

function LoveRenderer:load()
  love.window.setTitle("Pokémon Hangman")
  love.window.setMode(980, 620, { resizable = false })

  self.fonts.title = love.graphics.newFont(40)
  self.fonts.subtitle = love.graphics.newFont(18)
  self.fonts.word = love.graphics.newFont(34)
  self.fonts.body = love.graphics.newFont(22)
  self.fonts.small = love.graphics.newFont(16)
end

function LoveRenderer:drawBackground()
  local w, h = love.graphics.getDimensions()
  for i = 0, h do
    local t = i / h
    local r = palette.skyTop[1] * (1 - t) + palette.skyBottom[1] * t
    local g = palette.skyTop[2] * (1 - t) + palette.skyBottom[2] * t
    local b = palette.skyTop[3] * (1 - t) + palette.skyBottom[3] * t
    love.graphics.setColor(r, g, b)
    love.graphics.line(0, i, w, i)
  end

  love.graphics.setColor(1, 1, 1, 0.18)
  love.graphics.circle("fill", 120, 110, 90)
  love.graphics.circle("fill", w - 80, 90, 60)
end

function LoveRenderer:drawPokeball(cx, cy, radius)
  love.graphics.setColor(0.95, 0.20, 0.20)
  love.graphics.arc("fill", "pie", cx, cy, radius, math.pi, 2 * math.pi)
  love.graphics.setColor(0.97, 0.97, 0.97)
  love.graphics.arc("fill", "pie", cx, cy, radius, 0, math.pi)
  love.graphics.setColor(0.08, 0.08, 0.08)
  love.graphics.setLineWidth(4)
  love.graphics.circle("line", cx, cy, radius)
  love.graphics.line(cx - radius, cy, cx + radius, cy)
  love.graphics.setColor(0.97, 0.97, 0.97)
  love.graphics.circle("fill", cx, cy, radius * 0.2)
  love.graphics.setColor(0.08, 0.08, 0.08)
  love.graphics.circle("line", cx, cy, radius * 0.2)
end

function LoveRenderer:draw(view)
  local w, _ = love.graphics.getDimensions()
  self:drawBackground()

  love.graphics.setColor(palette.panel)
  love.graphics.rectangle("fill", 40, 38, w - 80, 540, 22, 22)

  love.graphics.setColor(palette.title)
  love.graphics.setFont(self.fonts.title)
  love.graphics.print("Pokémon Hangman", 80, 68)

  love.graphics.setColor(palette.subtitle)
  love.graphics.setFont(self.fonts.subtitle)
  love.graphics.print("F5: novo jogo   |   ESC: sair", 84, 118)

  self:drawPokeball(w - 120, 100, 42)

  love.graphics.setColor(palette.text)
  love.graphics.setFont(self.fonts.word)
  love.graphics.print(view.maskedWord, 84, 180)

  love.graphics.setFont(self.fonts.body)
  local attemptsColor = view.attemptsLeft <= 2 and palette.danger or palette.success
  love.graphics.setColor(attemptsColor)
  love.graphics.print("Tentativas: " .. tostring(view.attemptsLeft), 84, 260)

  love.graphics.setColor(palette.text)
  local errorsText = #view.wrongLetters > 0 and table.concat(view.wrongLetters, "  ") or "nenhum erro"
  love.graphics.print("Erros: " .. errorsText, 84, 300)

  local boxColor = view.gameOver and (view.won and palette.success or palette.danger) or palette.accent
  love.graphics.setColor(boxColor[1], boxColor[2], boxColor[3], 0.18)
  love.graphics.rectangle("fill", 80, 360, w - 160, 140, 16, 16)

  love.graphics.setColor(palette.text)
  love.graphics.print(view.message, 100, 390)
  love.graphics.print(view.statusLine, 100, 430)

  love.graphics.setFont(self.fonts.small)
  love.graphics.setColor(palette.subtitle)
  love.graphics.print(string.format("Placar: %d vitórias / %d derrotas", view.score.wins, view.score.losses), 84, 530)
end

return LoveRenderer
