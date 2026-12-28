# A Back Page podcast fansite

A [blog](https://www.backpagepod.co.uk) to compile episode summaries for the Back Page podcast.

## Local build

### Setup

1. **Install uv.** Use the standalone installer from [astral.sh](https://docs.astral.sh/uv/getting-started/installation/), or `brew install uv`. You don't need to install Python yourself, because uv manages it.
2. **Install Hugo.** In Dec 2026 my version was installed by Homebrew:

   ```
   hugo v0.170.1+withdeploy darwin/arm64 BuildDate=2026-11-17T16:38:13Z VendorInfo=Homebrew
   ```

3. **Clone the repo.** The themes (PaperMod and a PDF viewer shortcode) are git submodules, so fetch those too:

   ```sh
   git clone https://github.com/backpagepod/backpagepod.github.io.git ~/Developer/backpagepod.github.io
   cd ~/Developer/backpagepod.github.io
   git submodule update --init --recursive
   ```

4. **Set up Python.** This installs the Python version in `scripts/.python-version` and creates `scripts/.venv`:

   ```sh
   cd scripts
   uv sync
   ```

### Docker sandbox

To use Claude Code in a Docker sandbox, run this once inside each new sandbox. It installs Linux versions of Hugo and Python, and leaves the Mac's `scripts/.venv` alone:

```sh
bash scripts/sandbox_setup.sh
```

After upgrading Hugo on the Mac, change `HUGO_VERSION` in that script to match and run it again. The name scripts also need the sandbox to be allowed to reach `en.wikipedia.org`.

### Running

From the root directory:

```sh
hugo server -D
```

The `-D` flag also shows drafts.

### Creating a new episode post

To create a stub for a new episode, I open the Patreon RSS feed in Chrome and save it as `backpagepod.xml` in the root directory. This file is gitignored because the feed URL contains auth tokens. To get the RSS link, go to <https://www.patreon.com/cw/backpagepod/membership> and click **Other podcast apps**.

Then run the script, changing the date:

```sh
uv run --project scripts scripts/draft_from_feed.py --since 2026-12-01          # dry run
uv run --project scripts scripts/draft_from_feed.py --since 2026-12-01 --write  # create the posts
```


### Checking game names

If I'm listing game names, I copy them to the clipboard and run:

```sh
pbpaste | uv run --project scripts scripts/game_names.py | pbcopy
```

## Production build

A GitHub Action (`.github/workflows/hugo.yaml`) deploys the site to GitHub Pages.
