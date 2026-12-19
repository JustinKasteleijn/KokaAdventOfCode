module aoc/input

import std/os/file
import std/os/path

pub effect fs
  fun read-file(path: path): string

pub val fs-io = handler
  fun read-file(path)
    read-text-file(path)

pub fun load-input(file-path: string): fs string
  read-file(path(file-path))
