module main

import aoc/input
import aoc/parser
import aoc/listutils
import std/os/file
import std/os/path
import std/core/show
import std/core/int

fun main(): <fsys, div, exn, console|e> () {
  val input = fs-io { load-input("inputs/input.txt") }
  val (result, _) =
    run-state(input.slice, fn() {
      slice-uncons(fn() {
        val xs = lines(digit).parse()()
        return xs
      })
    })

  val numbers = result
    .map(fn(chars) parse-int(chars.string))
    .concat-maybe

  println(numbers
    .most-common
    .product
    .show)
  return ()
}

fun group-count(xs: list<int>) : div list<(int, int)> {
  match xs {
    Nil -> Nil
    Cons(x,xx) ->
      val (same, rest) = xx.span(fn(y) x == y)
      return Cons((x, same.length + 1), group-count(rest))
  }
}

fun most-common(xs: list<int>) : div list<int> {
  return xs
    .sort-asc
    .group-count
    .sort-on(snd, fn(x, y) x <= y)
    .map(fn(xt) xt.fst)
    .take(3)
}

fun least-common(xs: list<int>) : div list<int> {
  return xs
    .sort-asc
    .group-count
    .sort-on(snd, fn(x, y) x >= y)
    .map(fn(xt) xt.fst)
    .take(3)
}


fun product(xs: list<int>) : int {
  return foldl(xs, 1, fn(acc, x) x * acc)
}
