module Expr (Expr (..), Value (..), eval) where

data Expr
  = Int Int
  | Bool Bool
  | Add Expr Expr
  | If Expr Expr Expr
  | Eq Expr Expr
  deriving (Show)

data Value
  = IntVal Int
  | BoolVal Bool
  deriving (Show, Eq)

eval :: Expr -> Maybe Value
eval (Int n) = Just (IntVal n)
eval (Bool b) = Just (BoolVal b)
eval (Add lhs rhs) = case (eval lhs, eval rhs) of
  (Just (IntVal m), Just (IntVal n)) -> Just (IntVal (m + n))
  _ -> Nothing
eval (If cond conseq alt) = case eval cond of
  Just (BoolVal True) -> eval conseq
  Just (BoolVal False) -> eval alt
  _ -> Nothing
eval (Eq lhs rhs) = case (eval lhs, eval rhs) of
  (Just (IntVal m), Just (IntVal n)) -> Just (BoolVal (m == n))
  (Just (BoolVal p), Just (BoolVal q)) -> Just (BoolVal (p == q))
  _ -> Nothing
