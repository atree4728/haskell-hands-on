module PointFree (decAll, countIf, lastN, compose2) where

-- | > decAll xs = map (\x -> x - 1) xs
decAll :: [Int] -> [Int]
decAll = error "TODO"

-- | > countIf p xs = length (filter p xs)
countIf :: (a -> Bool) -> [a] -> Int
countIf = error "TODO"

-- | > lastN n xs = reverse (take n (reverse xs))
lastN :: Int -> [a] -> [a]
lastN = error "TODO"

-- | > compose2 f g x y = f (g x y)
compose2 :: (c -> d) -> (a -> b -> c) -> a -> b -> d
compose2 = error "TODO"
