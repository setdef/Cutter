# frozen_string_literal: true

require "test_helper"
require "support/bucket_test_case"
require "support/unread_checkout"

class ScoopBucketTest < BucketTestCase
  # A bucket's files, and where Cutter then writes a first manifest.
  PLACES = { { "README.md" => "x" } => "bucket/invoice.json", { "billing.json" => "{}" } => "invoice.json",
             { "bucket/billing.json" => "{}" } => "bucket/invoice.json" }.freeze
  FIRST = { "invoice-x64-mingw-ucrt.zip" => "x64" }.freeze
  # A fault that the manifest there has too, and one that the release brings.
  NEWCOMER = ->(text) { text.include?("1.3.0") ? %w[old new] : %w[old] }

  def test_puts_the_release_in_the_manifest_that_has_the_projects_addresses
    RecipeServer.serve(THERE) do |server|
      publish(server)

      assert_includes server.file(InvoiceManifest::PATH), '"version": "1.3.0"'
      assert_equal "Published invoice 1.3.0 to Scoop, in acme/shelf.\n", ran.summary
    end
  end

  def test_writes_the_first_manifest_where_scoop_looks_for_one
    PLACES.each { |there, path| assert_includes first(there, path), '"bin": "invoice.exe"' }
  end

  def test_refuses_a_manifest_with_a_fault_that_the_one_there_doesnt_have
    RecipeServer.serve(THERE) do |server|
      publish(server, faults: NEWCOMER)

      assert_equal ["Cutter can't publish v1.3.0 to Scoop: bucket/invoice.json: new"], ran.warnings
      assert_equal InvoiceManifest::TEXT, server.file(InvoiceManifest::PATH)
    end
  end

  def test_reads_no_manifest_through_a_symbolic_link
    RecipeServer.serve(THERE) do |server|
      server.link("bucket/linked.json", "invoice.json")
      publish(server)

      assert_equal "Published invoice 1.3.0 to Scoop, in acme/shelf.\n", ran.summary
    end
  end

  def test_passes_over_a_manifest_that_the_checkout_doesnt_read
    UnreadCheckout.open("linked.json") { assert_empty Cutter::Scoop::Bucket.new(it, nil, nil).recipes }
  end

  def test_says_that_a_name_has_the_version_when_that_leaves_no_first_manifest
    RecipeServer.serve({ "README.md" => "x" }) do |server|
      publish(server, files: { "invoice-1.3.0-x64-mingw-ucrt.zip" => "x64" })

      assert_equal ["Cutter can't publish v1.3.0 to Scoop: the name invoice-1.3.0-x64-mingw-ucrt.zip has the " \
                    "version before the platform; name the archive without it, or write the first manifest by hand"],
                   ran.warnings
    end
  end

  private

  def first(there, path)
    RecipeServer.serve(there) do |server|
      publish(server, files: FIRST)
      server.file(path)
    end
  end
end
