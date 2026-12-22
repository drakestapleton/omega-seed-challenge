# Omega Seed-Chain Bootstrap Challenge

Rebuild the Omega compiler `omc` from hand-written seed bytes on your own Linux machine (AArch64 or x86-64), and verify that every rung matches the published SHA-256 hashes and byte sizes.

```text
AArch64 v2: seed0.hex (408 B) -> hex1 (776 B) -> asm2 (2,464 B) -> om4 (14,224 B) -> omc s1/s2/s3 (625,676 B)
x86-64 v1:  seed0_x86_64.hex (328 B) -> hex1 (888 B) -> asm2 (2,134 B) -> om4 (15,950 B) -> omc_s1 -> omc s2/s3 -> omc_uni
```

No C compiler, assembler, or linker writes a byte of the chain. Canonical source lives at [interplane.io/drakestapleton/omega-mv](https://interplane.io/drakestapleton/omega-mv) (mirrored at [github.com/drakestapleton/omega-mv](https://github.com/drakestapleton/omega-mv) and [gitlab.com/drakestapleton/omega-seed-challenge](https://gitlab.com/drakestapleton/omega-seed-challenge)).

## Watch it pass

Public GitLab CI (`ubuntu:24.04` x86-64 runner) rebuilds the full chain and runs three negative controls (a tampered rung, a wrong published `omc` value, and a forged hash log must all fail), plus `result-check` on `results/*.log`:

- [gitlab.com/drakestapleton/omega-seed-challenge/-/pipelines](https://gitlab.com/drakestapleton/omega-seed-challenge/-/pipelines)

## Run it yourself

```sh
git clone https://github.com/drakestapleton/omega-mv.git
cd omega-mv
sh seed/challenge/run.sh
```

The script auto-selects `seed/challenge/expected.txt` on `Linux/aarch64` or `seed/challenge/expected-x86_64.txt` on `Linux/x86_64`, writes `build/seed/challenge/challenge.log`, and exits `0` on `CHALLENGE PASS`.

To check the older AArch64 v1 table:

```sh
sh seed/challenge/run.sh --expect seed/challenge/expected-v1.txt
```

## Post your result

- Open a GitLab merge request adding `results/<your-run>.log` at [gitlab.com/drakestapleton/omega-seed-challenge](https://gitlab.com/drakestapleton/omega-seed-challenge). GitLab CI `result-check` automatically checks every file in `results/*.log` against the matching published table (`expected.txt`, `expected-x86_64.txt`, or `expected-v1.txt`).
- Or open an issue with the **I reproduced it** template at [gitlab.com/drakestapleton/omega-seed-challenge](https://gitlab.com/drakestapleton/omega-seed-challenge) (mirror at [github.com/drakestapleton/omega-seed-challenge](https://github.com/drakestapleton/omega-seed-challenge)). Verify any pasted log locally with `sh check-result.sh <expected.txt> <challenge.log>`.

## Recorded results

- `results/drakestapleton-spark-gb10-20261221.log`: DGX Spark GB10, AArch64 v2 (`pin c945f974`)
- `results/drakestapleton-spark-gb10-20261027.log`: DGX Spark GB10, AArch64 v1 (`pin 369dbc96`)

## What a pass shows, and what it does not

- It shows your machine built the exact committed compiler binary from the pinned seed bytes and reached stage-to-stage fixed point.
- It is a fixed-output reproducibility match, not diverse double compilation, and a text log alone cannot prove a run happened on the machine it names.
- `check-result.sh` is intentionally POSIX `sh` host glue outside the compiler chain it checks.

## License

`Apache-2.0 WITH LLVM-exception`. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
