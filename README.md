# CKAD practice lab

Hands-on CKAD exercises for the KodeKloud Kubernetes playground, in two practice sets that live side by side in one repository. Each set is a self-contained folder with its own runner, helpers, README and exercises. You can work on one without touching the other, and run both on the same cluster at the same time.

| Set | Exercises | What it is | Details |
|---|---:|---|---|
| `ckad-topics/` | 63 | Grouped by exam topic. Each task has a reference solution. Includes mock exams and a score card. | [ckad-topics/README.md](ckad-topics/README.md) |
| `ckad-2025/` | 14 | Single exercises in the order of a 2025 CKAD practice guide | [ckad-2025/README.md](ckad-2025/README.md) |

## Quick start

From the repository root, put the set name first. Without a set, commands go to `ckad-topics`.

```bash
./ckad.sh                              # lists the sets, then the ckad-topics help
./ckad.sh ckad-topics list
./ckad.sh ckad-topics start secctx-2   # same as: ./ckad.sh start secctx-2
./ckad.sh ckad-2025 list
./ckad.sh ckad-2025 start 12
# Solve each task in the namespace printed in its question, then:
./ckad.sh ckad-topics validate secctx-2
./ckad.sh ckad-2025 validate 12
./ckad.sh ckad-topics cleanup secctx-2
./ckad.sh ckad-2025 cleanup 12
```

Or `cd` into a set and use its own runner: `cd ckad-2025 && ./ckad.sh list`. Exercise numbers belong to the set you choose, so `start 12` means different exercises in the two sets. Use the same set for setup, validation and cleanup.

---

## 1. Get the lab onto the KodeKloud playground

Open a **Kubernetes playground** in KodeKloud (any recent version, ideally ≥ 1.29) and use the terminal on
the `controlplane` node. You are `root` there and `kubectl` is already configured.

**Option A – one GitHub repository for both sets.** To publish a public copy, run this once on your laptop from the top-level `ckad/` folder after committing:

```bash
gh repo create ckad-prep --public --source=. --remote=origin --push
```

On each fresh playground, replace `YOUR-GITHUB-USERNAME` with the owner of that repository:

```bash
git clone --depth 1 https://github.com/YOUR-GITHUB-USERNAME/ckad-prep.git ~/ckad-prep
cd ~/ckad-prep
./ckad.sh ckad-topics preflight
./ckad.sh ckad-2025 list
```

When you edit either set, commit and push from the same checkout. Run `git pull --ff-only` in the playground checkout to pick up your changes.

**Option B – single file, no git.** On your laptop run `bash tools/make-bundle.sh`. It creates
`dist/ckad-prep-install.sh`, which contains both sets. Upload that file somewhere you can `curl`
(for example a secret GitHub gist) and run it on the playground:

```bash
curl -sL <raw-url-of-ckad-prep-install.sh> | bash
cd ~/ckad-prep && ./ckad.sh preflight
```

You can also open the file, copy all of it and paste it into the terminal. It is fairly big, so the paste takes a moment. The bundle is a snapshot, so rebuild it after every change.

Because each set is self-contained, you can also copy a single folder. [ckad-2025/README.md](ckad-2025/README.md) shows a paste-only way to do that.

> Playgrounds are reset after a while. With git, getting started again takes one `git clone`.

## 2. Repository layout

```
ckad.sh                     launcher: ./ckad.sh <set> <command>  (no set = ckad-topics)
tools/make-bundle.sh        packs the whole repository into dist/ckad-prep-install.sh
ckad-topics/                topic set, self-contained
  ckad.sh                   its runner (list, start, validate, solution, cleanup, exam, grade …)
  lib/common.sh             its helpers
  tools/                    install-podman.sh, install-local-path.sh, install-ingress-nginx.sh
  questions/<topic>-<n>/    question.md, setup.sh, validate.sh, solution.md, cleanup.sh
ckad-2025/                  2025 set, self-contained
  ckad.sh                   its runner (list, show, start, validate, cleanup)
  lib/lab.sh                its helpers
  questions/<nn>-<name>/    question.md, setup.sh, validate.sh, cleanup.sh
  work/                     files created by exercises 4, 6 and 14 (git-ignored)
```

## 3. Working on both sets

The two sets share nothing but the launcher and the bundler, so a change in one cannot break the other. Keep it that way:

- **Scripts only use files inside their own set.** Question scripts load their set's helpers with a relative path: `../../lib/common.sh` in `ckad-topics`, `../../lib/lab.sh` in `ckad-2025`. Don't load one set's helpers from the other. If both sets need the same helper, copy it.
- **Each set uses its own names on the cluster**, so exercises from both can be deployed together:

  | | `ckad-topics` | `ckad-2025` |
  |---|---|---|
  | Namespaces | the task id (`secret-1`, `netpol-4-mon`), labelled `ckad-prep=true` | `ckad25-<nn>` (plus `team1` in exercise 5), labelled `ckad-practice-pack=<id>` |
  | Local files | `/opt/ckad/<task-id>/` | `ckad-2025/work/<id>/` |
  | Runner state | `~/.ckad-prep/` (deployed tasks, exam timer) | none |
  | Image tags | `ckad-api`, `ckad-web`, `legacy-app`, `mystery-tool`, `registry.ckad.local:5000/…` | `myapp:v1`, `registry.local/myapp:v1` |
  | Ingress hosts | `*.ckad.local` | `web.example.com`, plus one rule without a host |

  Keep new exercises to these patterns. Cleanup in each set only removes what that set created. `ckad-topics cleanup-all` only touches tasks in its own state file.
- **Adding an exercise**: copy a folder inside the set and edit it. See [ckad-topics/README.md](ckad-topics/README.md#adding-your-own-task) for the topic set. In `ckad-2025` the folder name `<nn>-<name>` gives both the number and the namespace `ckad25-<nn>`.
- **Adding a third set**: create a folder with its own `ckad.sh` and `questions/`. The launcher picks it up automatically: `./ckad.sh <folder> list`.
- After a change, run its `validate.sh` against a fresh `setup.sh` on a playground, and rebuild the bundle if you use Option B.
