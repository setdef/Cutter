# frozen_string_literal: true

require "open3"

class ChildRuby
  # Bundler's variables would hand the child the gems of this project's
  # bundle.
  UNBUNDLED = %w[RUBYOPT RUBYLIB BUNDLE_GEMFILE BUNDLE_BIN_PATH BUNDLER_SETUP GEM_HOME GEM_PATH].to_h { [it, nil] }

  def self.capture(variables, *, stdin_data:)
    Open3.capture3(UNBUNDLED.merge(variables), Gem.ruby, *, stdin_data:)
  end
end
