module Main (main) where

import Test.Expr qualified
import Test.PointFree qualified
import Test.RLE qualified
import Test.Tasty

main :: IO ()
main =
  defaultMain $
    testGroup
      "exercises"
      [ Test.RLE.tests
      , Test.PointFree.tests
      , Test.Expr.tests
      ]
