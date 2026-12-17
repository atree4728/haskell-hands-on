module RLE (rle, unrle) where

-- | >>> rle "aaabcc"
-- [('a',3),('b',1),('c',2)]
rle :: String -> [(Char, Int)]
rle = error "TODO"

-- | >>> unrle [('a', 3), ('b', 1), ('c', 2)]
-- "aaabcc"
unrle :: [(Char, Int)] -> String
unrle = error "TODO"
