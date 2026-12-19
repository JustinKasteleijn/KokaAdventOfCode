module aoc/listutils

fun merge(
  xs: list<a>,
  ys: list<a>,
  cmp: (a, a) -> bool
) : div list<a> {
  match (xs, ys) {
    (Nil, _) -> ys
    (_, Nil) -> xs
    (Cons(x,xx), Cons(y,yy)) ->
      return if cmp(x, y)
          then Cons(x, merge(xx, ys, cmp))
          else Cons(y, merge(xs, yy, cmp))
  }
}

pub fun merge-sort(
  xs: list<a>,
  cmp: (a, a) -> bool
) : div list<a> {
  match xs {
    Nil          -> Nil
    Cons(_, Nil) -> xs
    _            ->
      val (left, right) = xs.split(xs.length / 2)
      return merge(
        merge-sort(left, cmp),
        merge-sort(right, cmp),
        cmp
      )
  }
}

pub fun sort-on(
  xs: list<a>,
  f: a -> b,
  cmp: (b, b) -> bool
) : div list<a> {
  return merge-sort(xs, fn(x, y) cmp(f(x), f(y)))
}

pub fun sort-desc(
  xs: list<int>
) : div list<int> {
  return merge-sort(xs, fn(x, y) x > y)
}

pub fun sort-asc(
  xs: list<int>
) : div list<int> {
  return merge-sort(xs, fn(x, y) x < y)
}
