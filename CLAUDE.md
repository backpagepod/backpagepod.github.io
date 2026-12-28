# Back Page fansite

Source for <https://www.backpagepod.co.uk>, an unofficial fansite for The Back Page, a video games podcast hosted by Samuel Roberts and Matthew Castle. I maintain the site; I am not one of the hosts. It is a Hugo site using the PaperMod theme, hosted on GitHub Pages.

See `README.md` for setup and everyday commands.

## Ground rules

- **Never commit or push unless I ask.** A push to `main` deploys the live site. Leave changes in the working tree and show me what changed.
- **The site's content is written by me, not AI.** Don't write summaries, opinions or commentary for a post. You can do the mechanical work: front matter, tables, formatting, and pulling lists (awards, picks, rankings, game names) out of transcripts for me to check.
- **Work in small batches** and keep changes consistent with the existing posts and theme.
- **Don't upgrade Hugo or PaperMod**, or edit files in the theme submodules, unless I ask.
- **Never print, copy or commit `backpagepod.xml`.** It is my private Patreon RSS feed and its URLs contain auth tokens. It is gitignored. Read it only through `scripts/draft_from_feed.py`.
- **This repo is public.** Don't put private information in any tracked file, including this one.
- Check the build after changing content or templates (see Commands).

## Layout

- `content/episode/<date>-<type>-<number>-<slug>/`: one folder per episode, with `index.md` and its images. `<type>` is `episode`, `xl` or `xxl`.
- `content/transcripts/`: MacWhisper transcripts. `hugo.yaml` excludes these from the site, but they are tracked in the repo.
- `scripts/`: a uv project of Python command line tools, standard library only.
- `layouts/`: my overrides of the theme. Prefer an override here to editing a theme.
- `themes/`: `PaperMod` and `hugo-embed-pdf-shortcode` are git submodules. `audio-shortcode` is mine and lives in this repo.
- `public/`, `resources/_gen/`: build output, gitignored.

## Commands

Run from the repo root:

```sh
hugo server -D                      # local preview, including drafts
hugo -D -d /tmp/backpage-site       # check the build without touching public/

uv run --project scripts scripts/draft_from_feed.py --since 2026-12-01          # dry run
uv run --project scripts scripts/draft_from_feed.py --since 2026-12-01 --write  # create draft posts

uv run --project scripts scripts/game_names.py "onimusha 2"
uv run --project scripts scripts/game_names.py -f notes.md    # one name per line
```

`film_names.py` and `tv_names.py` work the same way as `game_names.py`. They are separate copies, so a fix to the matching in one probably needs repeating in the others.

GitHub Actions (`.github/workflows/hugo.yaml`) pins its own Hugo version, which can differ from the local one.

### In a Docker sandbox (Linux)

- `bash scripts/sandbox_setup.sh` installs Hugo and Python. Run it once in a new sandbox; it is safe to rerun. After that, the commands above work as written.
- `scripts/.venv` belongs to macOS, so never let uv replace it. The setup script points `UV_PROJECT_ENVIRONMENT` at a folder outside the repo; check that it is set before running `uv`.
- The Hugo version is set in `scripts/sandbox_setup.sh` and should match my Mac's. Ask me before changing it.
- I run `hugo server` on my Mac, which picks up edits made here. Use Hugo in the sandbox to check builds.
- `pbpaste` and `pbcopy` don't exist. Use arguments, stdin or `-f`.
- The name scripts need access to `en.wikipedia.org`. `(LOOKUP FAILED)` means Wikipedia couldn't be reached. If that happens, tell me the names still need checking; don't treat them as verified.
- If `hugo` can't be installed, say the build is unchecked.

## Episode posts

Types: numbered main episodes (usually Fridays), XL and XXL episodes, and "What We've Been Playing" (WWBP) episodes, which are numbered main episodes.

`draft_from_feed.py` creates the stub, with `draft: true`. It skips episodes that already have a post and never overwrites a folder. The stub still needs its summary checked, a cover image, a tidy folder name and the content.

- **The folder name becomes the URL.** Tidy it while the post is a draft. Don't rename a published post's folder, because that breaks links.
- **Order of a post:** front matter, `[Play Episode](patreon link)`, the official description as a blockquote, images, then the content.
- **Images** go in the post's folder and use the `figure` shortcode with `alt` text. Credit the source in `caption`, as `Image Credit: name`.
- **Tags:** reuse existing ones. Common ones are Regular, XL, XXL, WWBP, Mailbag, GOTY, Draft, Games Court, Hall of Fame, Predictions, Film Club, Bond and Special Guest. Guests who appear on more than one episode (a full appearance, not just a brief message) also get a tag with their name; check earlier posts for the spelling.

Each format has its own layout, so start from the most similar earlier post:

| Format | Example in `content/episode/` |
|---|---|
| Draft (categories, pick table) | `2026-08-21-episode-291-ds-3ds-mega-draft` |
| WWBP (What We've Been Playing) (a list of games) | `2026-09-25-episode-296-wwbp-wolverine-silent-hill-townfall-orbitals` |
| Game Design Crimes (listener cases and verdicts) | `2026-04-17-episode-274-game-design-crimes` |
| Best games of the year | `2026-12-25-episode-308-the-best-games-of-2026` |
| Alternative Game of the Year awards | `2026-12-18-episode-307-the-alternative-game-of-the-year` |
| James Bond rewatch (awards, scores) | `2026-08-30-xxl-50-bond-dr-no` |
| Mailbag | `2026-10-02-episode-297-irrelevant-mailbag` |
| Top 10s or lists per host | `2026-11-16-xl-57-38-gaming-moments-you-wouldnt-want` |

Top 10s are in reverse order: an ordered list followed by `{reversed="reversed"}`.

## Extracting lists from transcripts

- For a recurring feature, copy award and category titles word for word from the earlier post, because I have already checked them. Flag any that are new, renamed or missing this time.
- Give each award or entry an HTML comment with its transcript timestamp: `<!-- TIMESTAMP 01:23:45 -->`.
- Add `<!-- CHECK: ... -->` wherever you are unsure: a possibly misheard name, the hosts disagreeing, a pick only one transcript has. Don't guess silently.
- Keep the hosts' own wording, lightly tidied. Don't embellish.
- I delete these comments as I check, so don't put them back.
- If a count doesn't match the episode title, tell me; don't pad or trim the list.

## Transcripts

Named `ep-NNN`, `xl-NNN` or `xxl-NNN`, zero-padded to three digits. Recent episodes have two versions, `-parakeet.md` and `-qwen.md`, from different speech models. Speakers are marked `**Samuel**` and timestamps `*00:22*`.

- **Use Parakeet as the base.** It is better at who is speaking and at numbers (N64, MI6), and its mistakes tend to be obvious nonsense.
- **Compare it with Qwen for names.** Where the two disagree, it is usually a name that needs checking. Qwen is often better on people and films, and sometimes has lines Parakeet missed.
- **Be wary of plausible names in Qwen.** It replaces unfamiliar names with familiar ones, such as "Gandalf" for Ganondorf and "Garuda" for Gerudo.
- Both can be wrong, so check that a name makes sense in context.
- Check that the transcript is for the right episode before using it. Files have been misnamed or duplicated before.

## Game, film and TV names

Names follow Wikipedia. The scripts apply these rules:

- Prefer the full title that opens the article to the page title: Dragon Quest IX: Sentinels of the Starry Skies.
- Prefer the European/PAL title: Sin and Punishment: Successor of the Skies, not Star Successor.
- Drop "(video game)", "(film)" or "(TV series)", but keep a year: Resident Evil 4 (2023).
- If several versions fit, the script joins them with `OR`. Leave the choice to me, or use the transcript to suggest one in a `CHECK` comment.
- For `(NOT FOUND)`, see how earlier posts spell the name, then ask me.

## Python

- Python version is pinned in `scripts/.python-version`. Use uv, not pip.
- Keep scripts to the standard library unless we agree to add a dependency.
- Scripts that write files should do a dry run by default, with `--write` to apply, and never overwrite existing posts.
