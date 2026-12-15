# katsa.arg

*Модуль API*

Разбор аргументов командной строки.

<!-- generated:begin -->
Low-level API `katsa.arg`.

## `parseGameArguments`

Source: ./source/katsa/init.lua:59

    function katsa.arg.parseGameArguments(argv)

Game arguments follow the game path: `katsa <game> --flag` passes `--flag`.
Options before the game path belong to the runtime. Arguments after a lone `--` are always
game arguments.
<!-- generated:end -->
