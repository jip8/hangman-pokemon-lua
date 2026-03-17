local http = require("socket.http")
local https = require("ssl.https")
local ltn12 = require("ltn12")
local json = require("dkjson")

local PokeApiPokemonRepository = {}
PokeApiPokemonRepository.__index = PokeApiPokemonRepository

local function normalize(str)
  return string.upper(str or "")
end

function PokeApiPokemonRepository.new(maxPokemonId, rng)
  local self = setmetatable({}, PokeApiPokemonRepository)
  self.maxPokemonId = maxPokemonId or 1025
  self.rng = rng or math.random
  return self
end

function PokeApiPokemonRepository:requestWithRedirects(currentUrl, depth)
  depth = depth or 0
  if depth > 3 then
    return nil, "Muitos redirecionamentos na PokeAPI"
  end

  local body = {}
  local client = currentUrl:match("^https://") and https or http
  client.TIMEOUT = 8

  local _, statusCode, headers = client.request({
    url = currentUrl,
    sink = ltn12.sink.table(body),
    redirect = false,
  })

  local code = tonumber(statusCode)
  if (code == 301 or code == 302 or code == 307 or code == 308) and headers and headers.location then
    return self:requestWithRedirects(headers.location, depth + 1)
  end

  if code ~= 200 then
    return nil, string.format("Falha ao buscar Pokémon (HTTP %s)", tostring(statusCode))
  end

  return table.concat(body), nil
end

function PokeApiPokemonRepository:fetchRandomName()
  local id = self.rng(1, self.maxPokemonId)
  local url = string.format("https://pokeapi.co/api/v2/pokemon/%d/", id)
  local payload, reqErr = self:requestWithRedirects(url, 0)

  if not payload then
    return nil, reqErr
  end

  local data, _, err = json.decode(payload)
  if err or type(data) ~= "table" then
    return nil, "Resposta JSON inválida da PokeAPI"
  end

  if type(data.name) ~= "string" or data.name == "" then
    return nil, "Nome do Pokémon não encontrado na resposta"
  end

  return normalize(data.name), nil
end

return PokeApiPokemonRepository
