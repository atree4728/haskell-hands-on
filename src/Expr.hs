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
eval = error "TODO"
