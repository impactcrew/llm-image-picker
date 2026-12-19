---
name: img
description: Finds free stock photos on Pexels and Pixabay and builds a page to pick from. Use when someone wants pictures for a website, a post or a design.
argument-hint: "[what to search for, commas for several]"
---

# Image search

Find free photos on Pexels, and optionally Pixabay, and build one page where the person can look through them, open each larger, download it or copy its address. What to search for: $ARGUMENTS

Everything here runs from the project folder. The one script is `search.sh` in this skill's `scripts` folder:

    ${CLAUDE_PLUGIN_ROOT}/skills/img/scripts/search.sh

Run it with `sh` and that full path, never `./search.sh` (it is not marked as a program). If the path above still reads `${CLAUDE_PLUGIN_ROOT}` rather than a real folder (the skill was installed on its own, not as a plugin), use the `scripts/search.sh` that sits beside this file, by its full path.

## 1. Check the key

    sh "${CLAUDE_PLUGIN_ROOT}/skills/img/scripts/search.sh" check

It prints `pexels: yes` or `pexels: no`, and the same for Pixabay. Pexels is needed; Pixabay is optional and adds illustrations and vector art.

If Pexels says no, set it up. Never ask the person to type or paste a key into this chat: whatever is typed here is sent to the AI company and may be kept. If they paste one anyway, tell them to make a new key on the site and use that one.

First run `printenv PACK_KEYS_FILE_IMAGE_SEARCH`. If it prints a path, the app you are in keeps one keys file for this skill that works in every project. Do not write to it. Tell the person, in a few plain words, to get a free Pexels key at https://www.pexels.com/api/ (sign up, no card needed, then copy the key), paste it after `PEXELS_API_KEY=` in that file and save, and open it for them (on a Mac `open -t` and the path). Pixabay, if they want it, goes after `PIXABAY_API_KEY=` in the same file (step 5 says where to find it). Skip steps 1 to 4.

If it prints nothing, the key goes in the project's `.env` file:

1. Make sure `.env` in the project has a `PEXELS_API_KEY=` line, and a `PIXABAY_API_KEY=` line under it. Create `.env` if there is none. If it exists, add only a line that is missing, and never change or remove anything else in it.
2. Make sure `.env` can never be shared: if the project has a `.gitignore`, it must have a `.env` line (add one if not); if the project keeps a history with git and has no `.gitignore`, create one holding `.env`.
3. Tell the person, in a few plain words: get a free Pexels key at https://www.pexels.com/api/ (sign up, no card needed, then copy the key), open the `.env` file in this project, paste the key straight after `PEXELS_API_KEY=` and save. Show the file's full path. On a Mac it opens in TextEdit with `open -t` and the path; on Windows with `notepad` and the path.
4. Say why in one sentence: a key kept in the project's `.env` never goes into the chat, stays off GitHub, and works for every search in this project. Another project needs the key pasted into its own `.env`.
5. For Pixabay, if they want it: they make a free account, and once signed in their key is shown at https://pixabay.com/api/docs/ in the Parameters table, on the `key` row. It goes after `PIXABAY_API_KEY=` in the same file. Never wait on Pixabay.

Then stop and wait for them to say it is saved, and run the check again.

## 2. Ask what they need

If no search words were given, ask, with buttons where the tool offers them:

- What to search for (commas for several searches, such as "massage therapy, healthy food").
- How many per search: 8, 12 or 20.
- Shape: any, landscape, portrait or square.
- Source, only when Pixabay has a key: Pexels, Pixabay or both.

With search words given, go straight on with 12, any shape, and every source that has a key.

## 3. Search

Pick the folder for this search's files inside the project: `dev/scratch/<today's date>-images/` when the project has a `dev/scratch/` folder, otherwise `image-picker/` at the project's top level, and then add `image-picker/` to `.gitignore` as in step 1, so these files are never shared or put live by accident.

For each search and each source:

    sh "${CLAUDE_PLUGIN_ROOT}/skills/img/scripts/search.sh" pexels "<search words>" <how many> <any|landscape|portrait|square> <folder>/pexels-<short label>.json

with `pixabay` in place of `pexels` for Pixabay. Use a short label per search, such as `coffee` or `massage`. The script prints `saved <file> (HTTP 200)` when it worked. Anything else, or a file with no results (Pexels answers with a `photos` list, Pixabay with `hits`), is said in one plain line, and the person can try other words.

## 4. Build the page

Read each saved file yourself and write one page, `index.html`, in the same folder. No other program is needed to read the files.

- One section per search, with its words as the heading. When both sources were used, each picture says which it came from.
- A grid of pictures with real alt text. A click opens the picture large in the middle of the page; a click outside it or Escape closes it.
- Under each picture: the creator's name, linking to their profile, and a "View on Pexels" (or Pixabay) link to the picture's own page, both opening in a new tab (`target="_blank" rel="noopener"`). Crediting the creator and linking back is a condition of both services.
- Two buttons on each: Download, a link to the large file with a `download` attribute, and Copy URL, which copies the full-size address with `navigator.clipboard`.
- Everything in the one file: its own styles, no outside fonts, styles or scripts, so it works offline. Plain and clean, no emoji.

Which fields to use:

| | Pexels (`photos[]`) | Pixabay (`hits[]`) |
|---|---|---|
| Creator | `photographer` | `user` |
| Creator link | `photographer_url` | `pageURL` |
| Picture's page | `url` | `pageURL` |
| Alt text | `alt` | `tags` |
| Small picture | `src.medium` | `webformatURL` |
| Large view and Download | `src.large2x` | `largeImageURL` |
| Copy URL | `src.original` | `largeImageURL` |

## 5. Show it

Give the page's full path and open it: `open` on a Mac, `xdg-open` on Linux, `start` on Windows.

Then check the pictures loaded, and offer other words, or to drop pictures they do not want and build the page again.

## Good to know

- Specific words find better pictures: "gut health supplements" beats "health". Words like "professional", "lifestyle" or "close up" help. To avoid people, search for the object itself.
- Pexels and Pixabay pictures are free to use under their own licences: https://www.pexels.com/license/ and https://pixabay.com/service/license-summary/.
