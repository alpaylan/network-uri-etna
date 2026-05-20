module Etna.Gens.Falsify where

import           Data.List.NonEmpty (NonEmpty(..))
import qualified Test.Falsify.Generator as F
import qualified Test.Falsify.Range     as FR

import Etna.Properties (PathSegmentsArgs(..))

ne :: [a] -> NonEmpty a
ne []     = error "Etna.Gens.Falsify.ne: empty list"
ne (x:xs) = x :| xs

-- RFC 3986 unreserved characters: never need percent-encoding so they
-- round-trip literally through parseURI / pathSegments.
unreservedChars :: [Char]
unreservedChars = ['a'..'z'] ++ ['A'..'Z'] ++ ['0'..'9'] ++ "-._~"

-- | An RFC3986-shaped absolute path: 1-6 segments of 1-8 unreserved
-- chars. Wider than the upstream "1-4 alphanumeric segments" so the
-- segments-splitting bug surfaces across a broad input distribution.
gen_path_segments_round_trip :: F.Gen PathSegmentsArgs
gen_path_segments_round_trip = do
  let segChars = ne unreservedChars
  segs <- F.list (FR.between (1 :: Word, 6))
                 (F.list (FR.between (1 :: Word, 8)) (F.elem segChars))
  pure (PathSegmentsArgs segs)
