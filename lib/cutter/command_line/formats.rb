# frozen_string_literal: true

require_relative "github_format"
require_relative "json_format"
require_relative "text_format"

module Cutter
  module CommandLine
    module Formats
      ALL = { "text" => TextFormat, "json" => JsonFormat, "github" => GitHubFormat }.freeze
    end
  end
end
