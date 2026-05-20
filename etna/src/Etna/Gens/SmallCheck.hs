{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE MultiParamTypeClasses #-}

module Etna.Gens.SmallCheck where

import qualified Test.SmallCheck.Series as SC

import Etna.Properties (PathSegmentsArgs(..))

-- | Path segments enumerate over a small unreserved-char alphabet. The
-- buggy `segments` drops trailing segments, so the bug shows up at
-- depth 0 with input ["a"] (single-segment witness) and at depth >= 1
-- with multi-segment inputs like ["a","b"]. Widened relative to the
-- upstream {a,b} alphabet to also include 'c' and a digit, keeping the
-- exhaustive enumeration tractable while covering more of the
-- unreserved character class.
series_path_segments_round_trip :: Monad m => SC.Series m PathSegmentsArgs
series_path_segments_round_trip = do
  nSegs <- SC.generate (\d -> [1 .. min (d + 1) 3])
  segs  <- replicateA nSegs genSegment
  pure (PathSegmentsArgs segs)
  where
    -- 4-char alphabet: two letters, one uppercase, one digit. Wider than
    -- the original {a,b}, but small enough that 3-segment exhaustive
    -- enumeration remains in the milliseconds at depth 5.
    segAlphabet :: [Char]
    segAlphabet = ['a', 'b', 'A', '0']

    genSegment = do
      len <- SC.generate (\d -> [1 .. min (d + 1) 2])
      replicateA len (SC.generate (\_ -> segAlphabet))

    replicateA :: Applicative f => Int -> f a -> f [a]
    replicateA 0 _ = pure []
    replicateA k f = (:) <$> f <*> replicateA (k - 1) f
