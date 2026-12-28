# frozen_string_literal: true

module BranchNamesDocuments
  # Settings files of the `trunk` and `stable` keys, for SettingsDocuments to
  # take in, each name by the rule of one name alone.
  #
  # Names that git takes for a branch, and that Cutter needs for nothing else.
  TAKEN_BY_GIT = ["main", "develop", "team/main", "v2.x", "1.0", "a.b", "it's", "caf\u00e9", "100%", "a#b", "@me", "@",
                  "a@b", "HEADS", "releases", "release/next", "bisecting", "main.locks",
                  "release/1.x", "v1.0.0/next"].freeze
  # Names that git refuses.
  REFUSED_BY_GIT = ["", "-main", "/main", "main/", "a//b", ".main", "a/.b", "a..b", "main.", "main.lock", "a.lock/b",
                    "HEAD", "a@{b", "a b", "a\tb", "a\nb", "main\n", "a~b", "a^b", "a:b", "a?b", "a*b", "a[b",
                    "a\\b", "a\u007fb"].freeze
  # Names that Cutter needs for something else, though git takes them.
  NEEDED = ["bisect", "bisect/x", "release", "release/1.0", "invoice/release/1.0", "release/1.0/next", "v1.0.0",
            "1.0.0", "invoice/v1.0.0", "v2.0.0-beta.1"].freeze

  USABLE = [*TAKEN_BY_GIT.flat_map { ["trunk: #{it.dump}\n", "stable: #{it.dump}\n"] },
            "trunk: main\nstable: production\n", "changelog: a.md\ntrunk: stable\nstable: trunk\n"].freeze
  UNUSABLE = [*(REFUSED_BY_GIT + NEEDED).flat_map { ["trunk: #{it.dump}\n", "stable: #{it.dump}\n"] },
              "trunk: 1.0\n", "trunk: null\n", "stable: [main]\n"].freeze
end
