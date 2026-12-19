pub effect state<s> {
  fun get(): s
  fun put(value: s): ()
}

pub fun run-state(
  initial: s,
  action: () -> <state<s>|e> a
): e (a, s) {
  var current := initial
  with handler {
    return(x) -> (x, current)
    fun get() -> current
    fun put(value) -> {
      current := value
      return ()
    }
  }
  return action()
}

pub effect parsable<s, a> {
  fun uncons(input: s): maybe<(a, s)>
}

pub fun slice-uncons(
  action: () -> <parsable<sslice, char>|e> a
) : e a{
  with handler {
    return(x) -> x
    fun uncons(input: sslice) -> input.next()
  }
  action()
}

pub alias parser-effects<s, i>
  = <state<s>, parsable<s, i>, exn, div>

pub type parser<s, i, a> {
  Parser(parse: () -> <parser-effects<s, i>> a)
}

pub fun exec-parser(
  p: parser<s, i, a>
) : <parser-effects<s, i>|e> a {
  return p.parse()()
}

pub val item: forall<s, i, e> parser<s, i, i> =
  Parser(fn() {
    val input = get()
    match uncons(input) {
      Just((x, rest)) -> {
        put(rest)
        return x
      }
      Nothing -> throw("Unexpected EOF")
    }
  })

pub fun satisfy(
  predicate: i -> bool
): parser<s, i, i> {
  Parser(fn() {
    val x = exec-parser(item)
    if predicate(x)
       then x
       else throw("value did not satisfy predicate")
  })
}

pub val digit   = satisfy(is-digit)
pub val alpha   = satisfy(is-alpha)
pub val lower   = satisfy(is-lower)
pub val upper   = satisfy(is-upper)
pub val space   = satisfy(is-white)
pub val newline = satisfy(fn(c: char) { c == '\n' })

pub fun many1(
  p: parser<s, i, a>
): parser<s, i, list<a>> {
  Parser(fn() {
    val first = exec-parser(p)
    val rest = exec-parser(many0(p))
    return Cons(first,rest)
  })
}

pub fun many0(
  p: parser<s, i, a>
): parser<s, i, list<a>> {
  Parser(fn() {
    var results := []
    var done := False

    while { !done } {
      val before = get()

      catch(
        fn(ex) {
          put(before)
          done := True
          ()
        },
        fn() {
          val x = exec-parser(p)
          results := Cons(x, results)
          ()
        }
      )
    }
    return reverse(results)
  })
}

pub val line = Parser(fn() {
  val chars = exec-parser(many1(satisfy(fn(c: char) { c != '\n' })))
  catch(
    fn(_) { () },
    fn() {
      val _ = exec-parser(newline)
      ()
    }
  )
  return chars
})

pub fun lines(
  p: parser<sslice, char, a>
): parser<sslice, char, list<list<a>>> {
  Parser(fn() {
    val line-slices = exec-parser(many1(line))
    return line-slices.map(fn(chars) {
      run-state(chars.string.slice, fn() {
        exec-parser(many1(p))
      }).fst
    })
  })
}
