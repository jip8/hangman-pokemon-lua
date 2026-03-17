# Pokémon Hangman em Lua

Jogo em **Lua + LÖVE** com:
- nome aleatório de Pokémon via **PokeAPI**
- interface gráfica com tema Pokémon
- placar em memória
- estrutura em **Clean Architecture**

## Estrutura

- `src/domain`: regras de negócio (entidade do jogo da força)
- `src/application`: casos de uso e orquestração
- `src/infrastructure`: acesso HTTP/PokeAPI
- `src/presentation`: renderização da UI no LÖVE
- `main.lua`: composition root e callbacks do LÖVE

## Requisitos (Arch Linux)

```bash
sudo pacman -S --needed love luarocks lua51 base-devel openssl
luarocks --lua-version=5.1 --tree=lua_modules install luasocket
luarocks --lua-version=5.1 --tree=lua_modules install luasec OPENSSL_LIBDIR=/usr/lib OPENSSL_INCDIR=/usr/include
luarocks --lua-version=5.1 --tree=lua_modules install dkjson
```

## Executar

```bash
cd /home/jip/projects/hangman-pokemon-game
love .
```

## Controles

- `A-Z`: tenta letra
- `F5`: novo jogo
- `ESC`: sair
