module RLE (rle, unrle) where

rle :: String -> [(Char, Int)]
rle [] = []
rle (c : cs) = (c, 1 + length run) : rle rest
  where
    (run, rest) = span (== c) cs

unrle :: [(Char, Int)] -> String
unrle = concatMap (\(c, n) -> replicate n c)
