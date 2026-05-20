module Etna.Gens.Hedgehog where

import           Hedgehog (Gen)
import qualified Hedgehog.Gen   as Gen
import qualified Hedgehog.Range as Range

import Etna.Properties (PathSegmentsArgs(..))

-- RFC 3986 unreserved characters: never need percent-encoding so they
-- round-trip literally through parseURI / pathSegments.
unreservedChars :: [Char]
unreservedChars = ['a'..'z'] ++ ['A'..'Z'] ++ ['0'..'9'] ++ "-._~"

-- | An RFC3986-shaped absolute path: 1-6 segments of 1-8 unreserved
-- chars. Wider than the upstream "1-4 alphanumeric segments" so the
-- segments-splitting bug surfaces across a broad input distribution.
gen_path_segments_round_trip :: Gen PathSegmentsArgs
gen_path_segments_round_trip = do
  segs <- Gen.list (Range.linear 1 6) genSegment
  pure (PathSegmentsArgs segs)
  where
    genSegment =
      Gen.string (Range.linear 1 8) (Gen.element unreservedChars)
