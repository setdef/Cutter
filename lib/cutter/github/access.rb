# frozen_string_literal: true

module Cutter
  module GitHub
    # The rights that a GitHub App's token is to have, on one repository.
    Access = Data.define(:repository, :permissions)

    class Access
      # @dynamic repository, permissions

      # What Cutter pushes with the App's token to a project, and no more.
      PUSHES = { contents: "write", workflows: "write" }.freeze

      def path = "repos/#{repository}/installation"

      def body
        # Without `repositories`, GitHub gives a token for every repository the
        # installation reaches.
        { repositories: [repository.split("/").last], permissions: }
      end
    end
  end
end
