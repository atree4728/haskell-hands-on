module Test.RLE (tests) where

import RLE
import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck

tests :: TestTree
tests =
  testGroup
    "rle"
    [ testGroup
        "examples"
        [ testCase (show s) $ rle s @?= runs
        | (s, runs) <-
            [ ("aaabcc", [('a', 3), ('b', 1), ('c', 2)])
            , ("abc", [('a', 1), ('b', 1), ('c', 1)])
            , ("aaaa", [('a', 4)])
            , ("", [])
            ]
        ]
    , testProperty "unrle (rle s) == s" $
        forAll smallString $
          \s -> unrle (rle s) === s
    , testProperty "adjacent characters differ and counts are positive" $
        forAll smallString $ \s ->
          let runs = rle s
              cs = map fst runs
           in all ((> 0) . snd) runs && and (zipWith (/=) cs (drop 1 cs))
    ]
  where
    -- 同じ文字が続きやすいよう、使う文字を絞る
    smallString = listOf (elements "ab")
