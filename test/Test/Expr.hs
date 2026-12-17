module Test.Expr (tests) where

import Expr
import Test.Tasty
import Test.Tasty.HUnit

tests :: TestTree
tests =
  testGroup
    "expr"
    [ testGroup
        "well-typed"
        [ Int 1 `evalsTo` Just (IntVal 1)
        , Bool True `evalsTo` Just (BoolVal True)
        , Add (Int 1) (Int 2) `evalsTo` Just (IntVal 3)
        , Add (Add (Int 1) (Int 2)) (Int 3) `evalsTo` Just (IntVal 6)
        , Eq (Int 1) (Int 1) `evalsTo` Just (BoolVal True)
        , Eq (Bool True) (Bool False) `evalsTo` Just (BoolVal False)
        , If (Eq (Add (Int 1) (Int 1)) (Int 2)) (Int 10) (Int 20) `evalsTo` Just (IntVal 10)
        , If (Bool False) (Int 10) (Int 20) `evalsTo` Just (IntVal 20)
        ]
    , testGroup
        "ill-typed"
        [ Add (Bool True) (Int 1) `evalsTo` Nothing
        , Add (Int 1) (Add (Bool True) (Int 1)) `evalsTo` Nothing
        , Eq (Int 1) (Bool True) `evalsTo` Nothing
        , If (Int 0) (Int 1) (Int 2) `evalsTo` Nothing
        ]
    , testGroup
        "only the chosen branch is evaluated"
        [ If (Bool True) (Int 1) (Add (Bool True) (Int 1)) `evalsTo` Just (IntVal 1)
        , If (Bool False) (Bool True) (Int 0) `evalsTo` Just (IntVal 0)
        ]
    ]
  where
    evalsTo expr expected = testCase (show expr) $ eval expr @?= expected
