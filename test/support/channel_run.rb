# frozen_string_literal: true

require "support/artifact_folder"
require "support/github_stand_in"

module ChannelRun
  def run(variables = {})
    # Extends a class whose `with` runs a channel's script in a folder with its
    # FILES, against a stand-in for GitHub and the channel that `answer` sets
    # up.
    GitHubStandIn.open do |stand_in|
      answer(stand_in)
      ArtifactFolder.open(self::FILES) { with(it, stand_in.url, variables) }
    end
  end
end
