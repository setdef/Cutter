# frozen_string_literal: true

require "open3"

class ChildRuby
  # Bundler's variables would hand the child the gems of this project's
  # bundle.
  UNBUNDLED = %w[RUBYOPT RUBYLIB BUNDLE_GEMFILE BUNDLE_BIN_PATH BUNDLER_SETUP GEM_HOME GEM_PATH].to_h { [it, nil] }
  # Without RubyGems the child finds Ruby's standard library, its default gems
  # included, and nothing `gem install` or `bundle install` put anywhere, so
  # where the gems are installed can't change what a script may require.
  STANDARD_LIBRARY_ONLY = "--disable-gems"
  # RubyGems loads RbConfig in every other Ruby, and the openssl.rb of
  # Outfit's Ruby for Windows reads it without requiring it.
  AS_WITH_RUBYGEMS = "-rrbconfig"

  def self.capture(variables, *, stdin_data:)
    Open3.capture3(UNBUNDLED.merge(variables), Gem.ruby, STANDARD_LIBRARY_ONLY, AS_WITH_RUBYGEMS, *,
                   stdin_data:)
  end
end
