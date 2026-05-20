module Etna.Gens.QuickCheck where

import qualified Test.QuickCheck as QC

import Etna.Properties (PathSegmentsArgs(..))

-- RFC 3986 unreserved characters: never need percent-encoding so they
-- round-trip literally through parseURI / pathSegments and exercise the
-- segment-splitting logic across a broad alphabet.
unreservedChars :: [Char]
unreservedChars = ['a'..'z'] ++ ['A'..'Z'] ++ ['0'..'9'] ++ "-._~"

-- | An RFC3986-shaped absolute path: 1-6 segments of 1-8 unreserved
-- chars each. Wider than the upstream "1-4 alphanumeric segments" so
-- the segments-splitting bug surfaces across a broad distribution of
-- segment counts, lengths and character classes.
gen_path_segments_round_trip :: QC.Gen PathSegmentsArgs
gen_path_segments_round_trip = do
  nSegs <- QC.choose (1, 6)
  segs  <- QC.vectorOf nSegs genSegment
  pure (PathSegmentsArgs segs)
  where
    genSegment = do
      len <- QC.choose (1, 8)
      QC.vectorOf len (QC.elements unreservedChars)
