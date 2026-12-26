# frozen_string_literal: true

module RefusedPush
  # A hook that has a repository refuse one push and take the next, as GitHub
  # refuses the run's token a push that it takes from an App's.
  HOOK = "#!/bin/sh\n[ -e refused ] && exit 0\ntouch refused\nexit 1\n"

  def self.once(repository)
    hook = File.join(repository, "hooks", "pre-receive")
    File.write(hook, HOOK)
    File.chmod(0o755, hook)
  end
end
