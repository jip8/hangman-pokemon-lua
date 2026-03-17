package.path = "./lua_modules/share/lua/5.1/?.lua;./lua_modules/share/lua/5.1/?/init.lua;./?.lua;" .. package.path
package.cpath = "./lua_modules/lib/lua/5.1/?.so;" .. package.cpath

local GameController = require("src.application.GameController")
local PokeApiPokemonRepository = require("src.infrastructure.PokeApiPokemonRepository")
local LoveRenderer = require("src.presentation.LoveRenderer")

local MAX_POKEMON_ID = tonumber(os.getenv("POKEMON_MAX_ID")) or 1025
local MAX_ATTEMPTS = tonumber(os.getenv("MAX_ATTEMPTS")) or 6

local controller
local renderer

function love.load()
  love.math.setRandomSeed(os.time())

  local repository = PokeApiPokemonRepository.new(MAX_POKEMON_ID, love.math.random)
  controller = GameController.new(repository, MAX_ATTEMPTS)

  renderer = LoveRenderer.new()
  renderer:load()

  controller:startNewGame()
end

function love.keypressed(key)
  local action = controller:handleKey(key)
  if action == "quit" then
    love.event.quit()
  end
end

function love.draw()
  renderer:draw(controller:getViewModel())
end
