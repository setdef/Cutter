# frozen_string_literal: true

require "test_helper"
require "support/bucket_test_case"

class ScoopBucketFollowingTest < BucketTestCase
  OLDER = InvoiceManifest::TEXT.gsub("1.2.0", "1.1.0")

  def test_moves_only_the_manifests_at_the_highest_version
    RecipeServer.serve({ **THERE, "bucket/invoice1.json" => OLDER }) do |server|
      publish(server)

      assert_includes server.file(InvoiceManifest::PATH), '"version": "1.3.0"'
      assert_equal OLDER, server.file("bucket/invoice1.json")
    end
  end

  def test_moves_a_sole_manifest_however_old_it_is
    RecipeServer.serve({ InvoiceManifest::PATH => OLDER }) do |server|
      publish(server)

      assert_includes server.file(InvoiceManifest::PATH), '"version": "1.3.0"'
    end
  end

  def test_keeps_a_patch_of_an_older_line_from_taking_people_back
    RecipeServer.serve({ InvoiceManifest::PATH => InvoiceManifest::TEXT, "bucket/invoice1.json" => OLDER }) do |server|
      publish(server, tag: "v1.1.1")

      assert_equal InvoiceManifest::TEXT, server.file(InvoiceManifest::PATH)
      assert_equal OLDER, server.file("bucket/invoice1.json")
    end
  end
end
