# frozen_string_literal: true

module NotBisectBranches
  SHA = "b" * 40
  # Names that aren't `bisect/` and a full SHA of lowercase hexadecimal
  # digits, among them near misses of `bisect/` and SHA.
  NAMES = ["trunk", "release/1.0", "bisect/feature", "bisect/#{SHA[0, 7]}", "bisect/#{SHA.upcase}",
           "bisect/#{SHA}/x", "bisect/../trunk", "bisect/#{SHA}\n", "x/bisect/#{SHA}", "refs/heads/bisect/#{SHA}",
           ""].freeze
end
