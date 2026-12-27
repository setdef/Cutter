# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm/delivery"
require "cutter/npm/listed"
require "cutter/version"

class NpmDeliveryAnswerTest < Minitest::Test
  class Silent
    def initialize(held)
      # npm takes each package and gives no answer to the publish.
      @held = held
    end

    def publish(_package, _tag) = "npm publish failed: timeout"

    def find(_name, _version) = Cutter::Npm::Listed.new({ "version" => "0.4.0", "dist" => { "integrity" => @held } })
  end
  Said = Struct.new(:text) do
    def summarize(line) = self.text = line
  end
  Package = Data.define(:name, :integrity) do
    def found(registry) = registry.find(name, "0.4.0")

    def dist_tag(_version, _registry) = "latest"

    def to_s = "#{name} 0.4.0"
  end

  def initialize(name)
    super
    @said = Said.new
  end

  def test_counts_a_package_as_published_that_npm_took_without_an_answer
    assert_equal [nil, "Published invoice 0.4.0 to npm."], published("sha512-a")
  end

  def test_gives_what_npm_said_when_it_has_another_file
    assert_equal ["npm publish failed: timeout", nil], published("sha512-b")
  end

  private

  def published(held)
    npm = Silent.new(held)
    [Cutter::Npm::Delivery.new(npm, npm, @said, nil).publish(Package.new("invoice", "sha512-a"), Cutter::Version.parse("0.4.0")),
     @said.text]
  end
end
