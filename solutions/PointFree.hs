module PointFree (decAll, countIf, lastN, compose2) where

-- | > decAll xs = map (\x -> x - 1) xs
-- > decAll    = map (\x -> x - 1)
-- >           = map (subtract 1)
decAll :: [Int] -> [Int]
decAll = map (subtract 1)

-- | > countIf p xs = length (filter p xs)
-- > countIf p    = length . filter p
-- >              = (length .) (filter p)
-- > countIf      = (length .) . filter
countIf :: (a -> Bool) -> [a] -> Int
countIf = (length .) . filter

-- | > lastN n xs = reverse (take n (reverse xs))
-- > lastN n    = reverse . take n . reverse
-- >            = (reverse .) ((. reverse) (take n))
-- > lastN      = (reverse .) . (. reverse) . take
lastN :: Int -> [a] -> [a]
lastN = (reverse .) . (. reverse) . take

-- | > compose2 f g x y = f (g x y)
-- > compose2 f g x   = f . g x
-- >                  = (f .) (g x)
-- > compose2 f g     = (f .) . g
-- >                  = (.) (f .) g
-- > compose2 f       = (.) ((.) f)
-- > compose2         = (.) . (.)
compose2 :: (c -> d) -> (a -> b -> c) -> a -> b -> d
compose2 = (.) . (.)
