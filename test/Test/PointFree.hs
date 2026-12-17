module Test.PointFree (tests) where

import PointFree
import Test.Tasty
import Test.Tasty.QuickCheck

tests :: TestTree
tests =
  testGroup
    "pointfree"
    [ testProperty "decAll" $ \(xs :: [Int]) ->
        decAll xs === map (\x -> x - 1) xs
    , testProperty "countIf" $ \(Fn (p :: Int -> Bool)) (xs :: [Int]) ->
        countIf p xs === length (filter p xs)
    , testProperty "lastN" $ \n (xs :: [Int]) ->
        lastN n xs === reverse (take n (reverse xs))
    , testProperty "compose2" $ \(Fn (f :: Int -> Int)) (Fn2 (g :: Int -> Int -> Int)) x y ->
        compose2 f g x y === f (g x y)
    ]
