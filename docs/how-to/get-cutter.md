# Get the command line

In this guide, you download `cutter`, Cutter's command line, from a release of Cutter, check the download, and run it. `cutter lint` checks your `.config/cutter.yml` and your changelog by the rules Cutter's workflows apply to them, before you push, `cutter init` writes `.config/cutter.yml` for you, and `cutter connect` sets up a package registry, Homebrew, Scoop, or WinGet to take your releases: [The command line](../reference/cli.md). Cutter's workflows don't need it.

You don't need Ruby. Each archive holds `cutter`, the Ruby it runs on, and Cutter's code, in one folder.

## Pick the archive for your computer

| Your computer | Archive |
| - | - |
| Linux on x86-64, with glibc 2.28 or later | `cutter-x86_64-linux.tar.gz` |
| Linux on ARM64, with glibc 2.39 or later | `cutter-aarch64-linux.tar.gz` |
| macOS 26 or later, on Apple silicon | `cutter-arm64-darwin.tar.gz` |
| Windows on x64 | `cutter-x64-mingw-ucrt.zip` |

Of these, a release of Cutter tries the archive for Linux on x86-64 alone before it publishes them. The other three have the same code of Cutter in them, and the Ruby that [Fledge](https://github.com/setdef/Fledge) builds for the system in the table. If `cutter --version` doesn't print the version on your computer, [open an issue](https://github.com/setdef/Cutter/issues/new).

Other computers, such as an Intel Mac, or Linux with musl, as Alpine has, have no archive.

A release that publishes `cutter` lists the four archives under **Assets**, beside `SHA256SUMS`, which holds each file's SHA-256 checksum. Earlier releases have no archive of `cutter`.

Use the `cutter` of the release your workflows pin. `cutter lint` checks by the rules of the release it came from, so a newer one can pass a setting that the workflows you pin refuse, and `cutter init` pins the jobs it shows at the tag of the release it came from. The commands in this guide download the newest release; for another, replace `latest/download` in each address with `download/` and the release's tag.

## On Linux or macOS

Download the archive and `SHA256SUMS`, here for macOS:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
curl -fLO https://github.com/setdef/Cutter/releases/latest/download/cutter-arm64-darwin.tar.gz
curl -fLO https://github.com/setdef/Cutter/releases/latest/download/SHA256SUMS
```
<!-- SPDX-SnippetEnd -->

Check the archive against `SHA256SUMS`. On macOS, run `shasum`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
shasum -a 256 --check --ignore-missing SHA256SUMS
```
<!-- SPDX-SnippetEnd -->

On Linux, run `sha256sum --check --ignore-missing SHA256SUMS`. Either prints a line for the archive:

```text
cutter-arm64-darwin.tar.gz: OK
```

`--ignore-missing` skips the files of the release that you didn't download. When the line says `FAILED`, and the command exits with 1, the archive isn't the one the release published: delete it, and run nothing from it.

Unpack the archive, and run `cutter` from the folder it makes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
tar -xzf cutter-arm64-darwin.tar.gz
./cutter-arm64-darwin/cutter --version
```
<!-- SPDX-SnippetEnd -->

It prints `cutter` and the version of the release you downloaded.

> [!WARNING]
> **On macOS, a download from a web browser doesn't run.** Safari, Chrome, and other browsers mark what they download as from the internet, `tar` passes the mark on to each file it unpacks, and macOS then ends `cutter` before it prints anything, with exit status 137. `curl` marks nothing. Once the archive has passed the check, remove the mark from the folder:
>
> <!--
> SPDX-SnippetBegin
> SPDX-License-Identifier: MIT-0
> SPDX-SnippetCopyrightText: 2026 setdef
> -->
> ```sh
> xattr -dr com.apple.quarantine cutter-arm64-darwin
> ```
> <!-- SPDX-SnippetEnd -->

## On Windows

In PowerShell, download the archive and `SHA256SUMS`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```powershell
Invoke-WebRequest https://github.com/setdef/Cutter/releases/latest/download/cutter-x64-mingw-ucrt.zip -OutFile cutter-x64-mingw-ucrt.zip
Invoke-WebRequest https://github.com/setdef/Cutter/releases/latest/download/SHA256SUMS -OutFile SHA256SUMS
```
<!-- SPDX-SnippetEnd -->

Check the archive against its line in `SHA256SUMS`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```powershell
$line = Select-String -Path SHA256SUMS -SimpleMatch -Pattern '  cutter-x64-mingw-ucrt.zip'
(Get-FileHash cutter-x64-mingw-ucrt.zip).Hash -eq $line.Line.Split(' ')[0]
```
<!-- SPDX-SnippetEnd -->

It prints `True`. When it prints `False`, the archive isn't the one the release published: delete it, and run nothing from it.

Unpack the archive, and run `cutter.exe` from the folder it makes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```powershell
Expand-Archive cutter-x64-mingw-ucrt.zip -DestinationPath .
.\cutter-x64-mingw-ucrt\cutter.exe --version
```
<!-- SPDX-SnippetEnd -->

## Run it by its name

Keep the folder whole, and put the folder itself on your `PATH`, so that your shell finds `cutter` in any folder. For the shell you are in, on Linux or macOS:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
export PATH="$PWD/cutter-arm64-darwin:$PATH"
```
<!-- SPDX-SnippetEnd -->

In PowerShell, `$env:Path = "$PWD\cutter-x64-mingw-ucrt;$env:Path"` does the same. To keep it on your `PATH` in later shells, add the folder the way your system keeps its `PATH`, such as a line in your shell's startup file.

> [!WARNING]
> **`cutter` alone, copied out of its folder, doesn't run.** It starts the Ruby and the code beside it, and stops with `this app is incomplete` when they aren't there. Move the whole folder instead. The folder's `bin` holds the app's Ruby, not `cutter`: put the folder on your `PATH`, not its `bin`.

## Upgrade or remove it

To upgrade, download the newer release's archive, check it, unpack it, and put its folder where the old one was. To remove `cutter`, delete its folder, and take it off your `PATH`. `cutter` keeps nothing outside its folder but the settings file that `cutter init` writes in your repository.

## Next

[Set up a project with `cutter init`](cutter-init.md) writes `.config/cutter.yml` for a project. [Push your gem to RubyGems.org](push-gems.md), [Publish your packages to npm](publish-to-npm.md), [Publish your wheels to PyPI](publish-to-pypi.md), [Publish your program through Homebrew](publish-to-homebrew.md), [Publish your program through Scoop](publish-to-scoop.md), and [Publish your app to WinGet](publish-to-winget.md) use `cutter connect`. [The command line](../reference/cli.md) lists every command, option, and exit status.
