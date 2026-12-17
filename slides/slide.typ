#import "@preview/touying:0.8.1": *
#import themes.university: *
#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.10": codly-languages
#import "code-steps.typ": code-steps
#import "@preview/fletcher:0.6.0": diagram

#set text(font: "IBM Plex Sans JP")
#show emph: it => box(skew(ax: -12deg, reflow: true, it.body))
#show math.equation: set text(font: "New Computer Modern Sans Math")
#show raw: set text(font: ("JetBrains Mono", "BIZ UDGothic"), features: (calt: 0))
#show link: set text(fill: rgb("#176B87"))
#show link: underline

#show: codly.lang-set_(languages: codly-languages)
#show: codly.set_(number-enabled: false, lang-position: top + right)
#show: codly.line-set_(fill: luma(238), inset: (x: 0.3em, y: 0.15em))
#show: codly.bubble-set_(fill: white, stroke: 0.6pt + luma(120))
#show: codly.bubble-show_(it => {
  set text(font: "IBM Plex Sans JP")
  it
})
#show raw.where(block: true): codly.new

#let slide-title(self) = context {
  let current = utils.current-heading(level: 2)
  if current == none { return }
  let index(loc) = utils.slide-counter.at(loc).first()
  let next = query(
    heading.where(level: 1).or(heading.where(level: 2)).after(current.location(), inclusive: false),
  ).at(0, default: none)
  let first = index(current.location())
  let last = if next == none { utils.slide-counter.final().first() } else { index(next.location()) - 1 }
  current.body
  if last > first [ (#(utils.slide-counter.get().first() - first + 1)/#(last - first + 1))]
}

#show: university-theme.with(aspect-ratio: "16-9", header: slide-title, config-info(
  title: [Haskell ハンズオン],
  author: [一木輝 \@atree4728],
  date: datetime.today(),
  contact: [hichiki\@is.s.u-tokyo.ac.jp],
))

#title-slide()


= Haskell の紹介

== 強く静的な型システム

- 静的な型システム：コンパイル時に型検査される。
- 強い型システム：型検査を通れば、型ミスマッチに起因するエラーが起きないことを保証する。

// 型システムの_強弱_には（少なくとも口語的には）グラデーションがある。
Haskell は_フツウ_#footnote[プロダクションに使われうるという意味]のプログラミング言語のうち、最も強く厳格な型システムを持つもののひとつ#footnote[㋔㋟㋗に配慮した表現]。

#let ocaml-vs-haskell(ocaml, haskell) = {
  show raw.where(block: true): set text(size: 0.7em)
  show raw.where(block: false): set text(size: 1.25em)
  grid(
    columns: (1fr, 1fr),
    column-gutter: 0.6em,
    ocaml, haskell,
  )
}

== 型による保証

#ocaml-vs-haskell(
  ```ocaml
  module S = Set.Make (Int)
  let a = S.of_list [1; 2; 3]
  let b = S.add 1 (S.of_list [2; 3])
  a = b  (* false *)
  ```,
  ```hs
  import qualified Data.Set as S
  a = S.fromList [1, 2, 3]
  b = S.insert 1 (S.fromList [2, 3])
  a == b  -- True
  ```,
)

- OCaml：`= : 'a -> 'a -> bool`
  - どんな値でもビット表現によって比較するが、しばしばセマンティクスとミスマッチする
  - 型付けには成功するが実行時例外が発生する場合も
- Haskell`== :: (Eq a) => a -> a -> Bool`
  - 等価性が定義されていない型では静的にエラーを出す

== 純粋関数

- 関数が*純粋（参照等価）* $<==>$ その関数は副作用を伴わない
  / ×: IO や stack 領域以外への read/write、計算の発散
- *純粋関数型言語* = すべての関数が純粋な関数型言語
  - OCaml は純粋関数型でない関数型言語
- 純粋関数型言語は、副作用を型で表現する
  - OCaml: `read_line : () -> string`
  - Haskell: `getLine :: IO String`

---

- ユーザからしても、コンパイラからしても、*素性が知れている*
  - 暗に状態を持ったりしないことがわかっている
    / →: ユニットテストしやすい
  - IO がないことがわかっている
    / →: 並列化してもよい
    / →: プログラムの実行をロールバック可能（STM）
    / →: 大胆な最適化（等式推論）

通常このような最適化には、エイリアス解析などの複雑な解析による正当性の証明が必要だが、純粋関数はそのふるまいが静的に保証されている。

== 拡張性

- Haskell は言語仕様と実装が分離されている
- *GHC (Glasgow Haskell Compiler)*：現代の de facto standard な Haskell の実装
- GHC は仕様に含まれない言語拡張をあまた実装している
  - `LambdaCase`：`\case` で `\x -> case x of`
  - `DataKinds`：値を型として使える → _Dependant Haskell_
  - `LinearTypes`：線型型 → _Linear Haskell_
  - `TemplateHaskell`：コンパイル時のコード生成 → _Template Haskell_
- _Liquid Haskell_#footnote[厳密には言語拡張ではなく GHC プラグイン]：篩型

= Haskell のインストール

== toolchain

- #link("https://play.haskell.org/")[Haskell Playground]
- #link("https://www.haskell.org/ghcup/")[GHCup]：Haskell 関連のツールチェーンを管理する CLI
  - インストールして `ghcup tui` を実行
    - GHC：コンパイラ・インタプリタ
    - fourmolu：モダンなフォーマッタ (optional)
    - hlint：リンタ (optional)
    - HLS：language server (optional)
    - cabal/stack：パッケージマネージャ（optional）
  - recommended: VSCode extension (optional)
    - Haskell, Haskell Syntax Highlighting

== 使い方

- `ghci`：インタプリタを起動

```
$ ghci
GHCi, version 9.10.3: https://www.haskell.org/ghc/  :? for help
ghci> 1 + 2
3
ghci> :t id
id :: a -> a
```

- `ghc`：コンパイル
- `runghc`：コンパイルして実行

= 具象構文

== データ型

`data` で代数的データ型を定義する。

#ocaml-vs-haskell(
  ```ocaml
  type shape =
    | Circle of float
    | Rect of float * float

  let shapes =
    [Circle 1.5; Rect (3., 4.)]
  ```,
  codly.new(
    ```hs
    data Shape
      = Circle Double
      | Rect Double Double
      deriving Show

    shapes :: [Shape]
    shapes = [Circle 1.5, Rect 3 4]
    ```,
    callouts: (
      (line: 1, pointer: 8, body: [型・コンストラクタは大文字]),
      (line: 4, pointer: 13, body: [`show :: Shape -> String` を自動導出]),
      (line: 6, pointer: 8, body: [`::` で型注釈]),
      (line: 7, pointer: 28, body: [`3` も `Double` になる]),
    ),
  ),
)

---

`type`, `data`, `newtype` の 3 種類のデータ型の定義がある。

#ocaml-vs-haskell(
  ```ocaml
  type name = string

  type user_id = UserId of int [@@unboxed]

  type user = {
    id : user_id;
    name : name;
  }
  ```,
  codly.new(
    ```hs
    type Name = String

    newtype UserId = UserId Int

    data User = User
      { userId :: UserId
      , userName :: Name
      }
    ```,
    callouts: (
      (line: 1, pointer: 2, body: [単なる alias]),
      (line: 3, pointer: 4, body: [実行時には消えるが、型検査時には `Int` と別の型]),
    ),
  ),
)

== 関数定義

型注釈を別の行に書き、`f x y = …` で定義する

#ocaml-vs-haskell(
  ```ocaml
  (* 拡張ユークリッドの互除法 *)
  let rec egcd a b : int * int * int =
    if b = 0 then (a, 1, 0)
    else
      let (g, x, y) = egcd b (a mod b) in
      (g, y, x - (a / b) * y)
  ```,
  codly.new(
    ```hs
    {- 拡張ユークリッドの互除法 -}
    egcd :: Int -> Int -> (Int, Int, Int)
    egcd a b =
      if b == 0
        then (a, 1, 0)
        else
          let (g, x, y) = egcd b (mod a b)
          in (g, y, x - div a b * y)
    ```,
    callouts: (
      (line: 2, pointer: 30, body: [タプル型の区切りは `,`]),
      (line: 3, pointer: 2, body: [`let` も `rec` も不要]),
      (line: 7, pointer: 32, body: [`mod`, `div` は関数]),
    ),
  ),
)

- コメントは `--`（行）と `{- -}`（ブロック）
- タプルもリストも `,` で区切る

== パターンマッチ

`match-with` ではなく `case-of` でパターンマッチする。

#ocaml-vs-haskell(
  ```ocaml
  let area shape = match shape with
    | Circle r -> Float.pi *. r *. r
    | Rect (w, h) -> w *. h
  ```,
  codly.new(
    ```hs
    area :: Shape -> Double
    area shape = case shape of
      Circle r -> pi * r * r
      Rect w h -> w * h
    ```,
    callouts: (
      (line: 3, pointer: 3, body: [先頭に `|` は書かず、インデントを揃える]),
      (line: 4, pointer: 9, body: [引数はタプルにしない]),
    ),
  ),
)

---

関数の引数に対するパターンマッチにはいくつかの記法がある。

#code-steps(
  ```hs
  area :: Shape -> Double
  area shape = case shape of
    Circle r -> pi * r * r
    Rect w h -> w * h
  ```,
  ("area shape = case shape of": "area = \\case"),
  [
    - `\case` は `\x -> case x of` の略（OCaml の `function`）
      - `LambdaCase` 拡張が必要
    - 無名関数の記法 `\x -> e` を意識している
  ],
  ```hs
  area :: Shape -> Double
  area (Circle r) = pi * r * r
  area (Rect w h) = w * h
  ```,
  [
    - 関数定義の左辺に直接パターンを書ける（もっともよく使う形）
    - 上からマッチする
  ],
)

---

リストは `[]` と `x : xs` で分解する

#ocaml-vs-haskell(
  ```ocaml
  let rec total_area = function
    | [] -> 0.
    | s :: ss -> area s +. total_area ss
  ```,
  codly.new(
    ```hs
    totalArea :: [Shape] -> Double
    totalArea [] = 0
    totalArea (s : ss) =
      area s + totalArea ss
    ```,
    callouts: (
      (line: 2, pointer: 11, body: [空リスト]),
      (line: 3, pointer: 11, body: [コンストラクタを含むパターンは括弧で囲む]),
    ),
  ),
)

- OCaml と Haskell で型注釈と cons の記号が逆になっている

---

リテラルやタプルもパターンになる

#ocaml-vs-haskell(
  ```ocaml
  let rec egcd a b =
    match b with
    | 0 -> (a, 1, 0)
    | _ ->
      let (g, x, y) = egcd b (a mod b) in
      (g, y, x - (a / b) * y)
  ```,
  codly.new(
    ```hs
    egcd :: Int -> Int -> (Int, Int, Int)
    egcd a 0 = (a, 1, 0)
    egcd a b =
      let (g, x, y) = egcd b (mod a b)
      in (g, y, x - div a b * y)
    ```,
    callouts: (
      (line: 2, pointer: 8, body: [リテラルのパターン]),
      (line: 4, pointer: 11, body: [タプルのパターンで分解]),
    ),
  ),
)

---

guard によって、パターンではなく条件で分岐できる。

#ocaml-vs-haskell(
  ```ocaml
  let describe s =
    let a = area s in
    if a > 10. then
      "large: " ^ string_of_float a
    else "small"
  ```,
  codly.new(
    ```hs
    describe :: Shape -> String
    describe s
      | a > 10    = "large: " <> show a
      | otherwise = "small"
      where
        a = area s
    ```,
    callouts: (
      (line: 3, pointer: 3, body: [guard]),
      (line: 3, pointer: 27, body: [連接（OCaml の `^`）]),
      (line: 4, pointer: 9, body: [単なる `True`]),
      (line: 5, pointer: 5, body: [後置の局所定義]),
    ),
  ),
)

- Haskell では不等号は `/=`
  - `<>` は連接（実は半群一般の積）

== 演算子

関数は中置に、演算子は前置にできる

#ocaml-vs-haskell(
  ```ocaml
  10 mod 3
  ( mod ) 10 3
  ( + ) 1 2
  List.fold_left ( + ) 0 xs
  ```,
  codly.new(
    ```hs
    10 `mod` 3
    mod 10 3
    (+) 1 2
    foldr (+) 0 xs
    ```,
    callouts: (
      (line: 1, pointer: 6, body: [バッククォートで囲むと中置]),
      (line: 3, pointer: 2, body: [括弧で囲むと前置]),
    ),
  ),
)

- 算術演算子は多相にふるまう
  - `+.` や `*.` はない

---

セクション：演算子の部分適用を柔軟に書ける

#ocaml-vs-haskell(
  ```ocaml
  List.map (fun x -> x + 1) xs
  List.map (fun x -> 2 * x) xs
  List.map (fun x -> x / 2) xs
  List.map (fun x -> (x, true)) xs
  ```,
  codly.new(
    ```hs
    map (+ 1) xs
    map (2 *) xs
    map (`div` 2) xs
    map (, True) xs
    ```,
    callouts: (
      (line: 1, pointer: 7, body: [`\x -> x + 1` の略]),
      (line: 3, pointer: 9, body: [バッククォートとも組み合わせられる]),
      (line: 4, pointer: 8, body: [tuple section (`TupleSections` 拡張が必要)]),
    ),
  ),
)

- `(,)` はタプルを作る 2 引数関数：`(,) 1 2 == (1, 2)`
- 罠：`(- 1)` はセクションではなく負の数 $->$ `subtract 1` を使う

== リスト内包表記

集合の内包的記法 ${f(x) | x in X, P(x)}$ に倣ってリストを作る#footnote[OCaml 側の `range` は自前で定義]

#ocaml-vs-haskell(
  ```ocaml
  let range n = List.init n (fun i -> i + 1)
  let triples n =
    range n |> List.concat_map (fun c ->
    range c |> List.concat_map (fun b ->
    range b |> List.filter_map (fun a ->
      if a * a + b * b = c * c
      then Some (a, b, c)
      else None)))
  ```,
  codly.new(
    ```hs
    triples :: Int -> [(Int, Int, Int)]
    triples n =
      [ (a, b, c)
      | c <- [1 .. n]
      , b <- [1 .. c]
      , a <- [1 .. b]
      , a ^ 2 + b ^ 2 == c ^ 2
      ]
    ```,
    callouts: (
      (line: 4, pointer: 4, body: [生成]),
      (line: 4, pointer: 14, body: [`Enum`型クラス]),
      (line: 7, pointer: 7, body: [条件]),
    ),
  ),
)

- 本当はモナドの糖衣構文になっている

== IO

`do` の中に IO action を順に並べる

#ocaml-vs-haskell(
  ```ocaml
  let () =
    let line = read_line () in
    let (a, b) =
      Scanf.sscanf line "%d %d"
        (fun a b -> (a, b)) in
    let (g, x, y) = egcd a b in
    Printf.printf "gcd = %d\n" g;
    Printf.printf "(%d, %d)\n" x y
  ```,
  codly.new(
    ```hs
    main :: IO ()
    main = do
      line <- getLine
      let [a, b] = map read (words line)
          (g, x, y) = egcd a b
      putStrLn ("gcd = " <> show g)
      print (x, y)
    ```,
    callouts: (
      (line: 2, pointer: 8, body: [IO アクションを順に実行（モナド一般の記法）]),
      (line: 3, pointer: 8, body: [IO 文脈から値を取り出す]),
      (line: 4, pointer: 4, body: [`do` 内では `in` は書かない]),
      (line: 7, pointer: 5, body: [`putStrLn . show`]),
    ),
  ),
)

- モナドの章でちゃんと理解すればよい

== 関数適用と関数合成

#code-steps(
  ```hs
  sumSqEven :: [Int] -> Int
  sumSqEven xs =
    sum (map (^ 2) (filter even xs))
  ```,
  [
    - 「偶数を取り出し、2 乗し、足す」
    - 括弧の入れ子が深くなって読みにくい
  ],
  ("sum (map (^ 2) (filter even xs))": "sum $ map (^ 2) $ filter even xs"),
  [
    - `$ :: (a -> b) -> a -> b`：最低優先度、右結合の関数適用
      - `f $ g $ h x` は `f (g (h x))`
      - OCaml の `@@` と同じ
  ],
  ("sum $ map (^ 2) $ filter even xs": "sum . map (^ 2) . filter even $ xs"),
  [
    - 関数合成 `. :: (b -> c) -> (a -> b) -> a -> c`
      - `(f . g) x = f (g x) = f $ g x`
      - OCaml では `Fun.compose`
  ],
  ("sumSqEven xs": "sumSqEven", " $ xs": ""),
  [
    - η 簡約する
    - *ポイントフリースタイル*：引数を受けずに関数合成だけで書く
      - Haskell では非常に好まれる
  ],
)

= 評価戦略

== 復習

λ 計算の文脈では、ひとつの項に対して β-redox が複数存在する場合がある。
これをどの順序で評価するかを定めるのが*評価戦略*だった。

- *値呼び (call-by-value)*：引数位置 → 関数位置 → 適用
  - Haskell 以外のおおよそすべての言語で採用
- *名前呼び (call-by-name)*：必要になるまで評価を遅延
  - パフォーマンス面で劣るが、無限ループしにくい
- *必要呼び (call-by-need)*：名前呼び + 同じ変数を評価するのは一度だけ
  - しばしば*遅延評価*と呼ばれる

== 遅延評価の功罪

=== Pros

- 数学的な取り扱いの容易さ
- 「副作用への誘惑を断ち切った」

=== Cons

- 予測可能性に乏しい
  - チューニングが困難 → プロファイリングが前提
- メモリリークしやすい
- `foldl` / `foldl'` のように、関数が遅延評価・正格評価で 2 通り提供されることがある

== Strict Haskell

Haskell を正格にしたいという野心的な人々によって、2 つの GHC 拡張が実装された。

- `Strict` 拡張
  - すべての評価戦略を値呼びにする
  - あまり使われていない
    - 意識せずとも、Haskell のイディオムは遅延評価に依存している部分がある
- `StrictData` 拡張
  - よく使われて、副作用（一般用語）が少ない

= 多相な関数

== 多相性

プログラミング言語理論において、型システムの多相性にはいくつのもパターンが存在するが、ここでは以下の 2 つを取り上げる：

- パラメトリック多相
  - `id :: a -> a` みたいな
- アドホック多相：具体型によって実装を変える
  - C++ の overload

== Free theorem

- 関数を多相に書くということは、シグネチャが抽象的になる
- その上、具体的な型に感知しないことが表明されるのでその実装についての情報量は増える
  - Free theorem
- #link("https://hoogle.haskell.org/")[Hoogle]
  - 型だけで関数を検索

== パラメトリシティ・クイズ

```hs
f :: (a -> b) -> [a] -> [b]
g :: (a -> [b]) -> [a] -> [b]
i :: b -> (a -> b) -> Maybe a -> b
h :: (b -> Maybe (a, b)) -> b -> [a]
```

---

= GADTs

// 型安全な評価器
// 最初に 通常の data で書いて、GADT 記法にして、コンストラクタの返り値をコンストラクタに依存させる
// 存在型

= 型クラス

== 型クラス

- 型クラス：adhoc 多相をサポートするための機能

---


= モナドなど

== モナド

$cal(C)$ を圏とする。
$cal(C)$ 上の*モナド*とは、
- 自己関手 $T: cal(C) -> cal(C)$
- 自然変換 $η: 1_cal(C) -> T$
- 自然変換 $μ: T^2 -> T$
の組であって、次の図式を可換にするようなもの：

// ここに可換図式を書いて

// - functor, applicative, monad, traversable
