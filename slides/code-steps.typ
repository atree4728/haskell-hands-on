#import "@preview/touying:0.8.0": alternatives
#import "@preview/codly:2.0.0" as codly

/// 行単位の LCS による差分を、diff の行（行頭が ` `, `-`, `+`）の配列で返す。
#let line-diff(old, new) = {
  let (xs, ys) = (old.split("\n"), new.split("\n"))
  let (m, n) = (xs.len(), ys.len())
  // lcs.at(i).at(j)：xs.slice(i) と ys.slice(j) の LCS の長さ
  let lcs = range(m + 1).map(_ => (0,) * (n + 1))
  for i in range(m - 1, -1, step: -1) {
    for j in range(n - 1, -1, step: -1) {
      lcs.at(i).at(j) = if xs.at(i) == ys.at(j) {
        lcs.at(i + 1).at(j + 1) + 1
      } else {
        calc.max(lcs.at(i + 1).at(j), lcs.at(i).at(j + 1))
      }
    }
  }
  let (i, j) = (0, 0)
  let lines = ()
  while i < m or j < n {
    if i < m and j < n and xs.at(i) == ys.at(j) {
      lines.push(" " + xs.at(i))
      (i, j) = (i + 1, j + 1)
    } else if j == n or (i < m and lcs.at(i + 1).at(j) >= lcs.at(i).at(j + 1)) {
      lines.push("-" + xs.at(i))
      i += 1
    } else {
      lines.push("+" + ys.at(j))
      j += 1
    }
  }
  lines
}

/// `code` 中にちょうど 1 回現れる `old` を `new` に置き換える。
#let replace-once(code, old, new) = {
  let count = code.matches(old).len()
  assert(
    count == 1,
    message: "code-steps: `" + old + "` must occur exactly once, but occurs " + str(count) + " times",
  )
  code.replace(old, new)
}

#let is-code(it) = type(it) == content and it.func() == raw and it.block

/// 差分を codly の diff として描く。
/// 変更のない段階でも +/- の列幅を確保し、段階間でコードが横にずれないようにする。
#let render-diff(lines, lang) = codly.new(
  lines.join("\n"),
  lang: "diff-" + lang,
  gutters: (
    codly.gutter-column(
      values: lines.map(line => if line.starts-with(regex("[+-]")) { line.first() }),
      width: 1em,
      align: center,
    ),
  ),
)

/// 高さを揃えて、どの subslide でも後続の要素が動かないようにする。
#let equalize(items) = items.map(item => layout(size => {
  let height = calc.max(..items.map(it => measure(it, width: size.width).height))
  block(width: 100%, height: height, item)
}))

/// コードを段階的に書き換え、各段階を直前の段階との差分として subslide ごとに表示する。
///
/// `steps` は次の要素の列：
/// - 辞書 `("old": "new", ..)`：直前のコードの置換によって次の段階を作る
/// - block の raw：直前のコード全体を置き換えて次の段階を作る
/// - それ以外の content：その時点の段階に付ける注釈
///
/// ```typ
/// #code-steps(
///   ```hs
///   f xs = sum (map g xs)
///   ```,
///   [注釈],
///   ("sum (map g xs)": "sum $ map g xs"),
///   [次の段階の注釈],
/// )
/// ```
#let code-steps(base, ..steps) = {
  assert(is-code(base), message: "code-steps: the first argument must be a code block")
  let versions = (base.text,)
  let notes = (none,)
  for step in steps.pos() {
    if type(step) == dictionary {
      versions.push(step.pairs().fold(versions.last(), (code, (old, new)) => replace-once(code, old, new)))
      notes.push(none)
    } else if is-code(step) {
      versions.push(step.text)
      notes.push(none)
    } else {
      assert(notes.last() == none, message: "code-steps: each step takes at most one note")
      notes.last() = step
    }
  }

  // 最初の段階は自分自身との差分（変更なし）として描く
  let diffs = versions.zip((versions.first(),) + versions).map(((new, old)) => line-diff(old, new))
  alternatives(position: top + left, ..equalize(diffs.map(lines => render-diff(lines, base.lang))))
  if notes.any(note => note != none) {
    alternatives(position: top + left, ..notes.map(note => if note == none { [] } else { note }))
  }
}
