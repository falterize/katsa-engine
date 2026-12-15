# katsa.arg

*API module*

Parsing command-line arguments.

<!-- generated:begin -->
Low-level API `katsa.arg`.

## `parseGameArguments`

Source: ./source/katsa/init.lua:59

    function katsa.arg.parseGameArguments(argv)

Game arguments follow the game path: `katsa <game> --flag` passes `--flag`.
Options before the game path belong to the runtime. Arguments after a lone `--` are always
game arguments.
<!-- generated:end -->
