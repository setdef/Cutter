# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/home"

class NpmAccountHomeTest < Minitest::Test
  def initialize(name)
    super
    @home = Cutter::NpmAccount::Home.new
  end

  def teardown = @home.remove

  def test_keeps_a_code_in_a_file_that_only_the_person_can_read
    # Windows has no such bits, and gives every file the same.
    private_file = File.join(@home.folder, "private")
    File.write(private_file, "", perm: 0o600)
    @home.confirm("123456")

    assert_equal ["otp=123456\n", File.stat(private_file).mode], [File.read(file), File.stat(file).mode]
  end

  def test_forgets_a_code
    @home.confirm("123456")
    @home.forget

    refute_path_exists file
  end

  def test_keeps_a_login_apart_from_the_persons_settings
    settings = Array.new(2) { @home.variables["NPM_CONFIG_USERCONFIG"].tap { @home.keep_login } }

    assert_equal [nil, File.join(@home.folder, "user")], settings
  end

  def test_leaves_no_folder_behind
    folder = @home.folder
    2.times { @home.remove }

    refute_path_exists folder
  end

  private

  def file = @home.variables.fetch("NPM_CONFIG_GLOBALCONFIG")
end
