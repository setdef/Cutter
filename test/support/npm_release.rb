# frozen_string_literal: true

require "json"
require "support/npm_tarball"

class NpmRelease
  def initialize(hub)
    # The newest release of acme/invoice, as the person's gh tells of it.
    @hub = hub
  end

  def out(tag, message)
    # GitHub has the release of `tag`, whose commit has `message`.
    @hub.say("api --method GET repos/acme/invoice/releases?per_page=100",
             JSON.generate([{ tag_name: tag, draft: false, prerelease: false }]))
    @hub.say("api --method GET repos/acme/invoice/commits/#{tag}",
             JSON.generate({ commit: { message: "chore: release #{tag}\n\n#{message}\n" } }))
  end

  def built(*manifests)
    # What the run of the release put in its artifact.
    @hub.keep(manifests.to_h do |manifest|
      stated = { version: "0.4.0", repository: "github:acme/invoice", **manifest }
      ["#{stated[:name].tr('/', '-')}.tgz", NpmTarball.of(stated)]
    end)
  end
end
