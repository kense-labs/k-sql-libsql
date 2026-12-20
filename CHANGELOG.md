# Changelog

All notable changes to `k-sql-libsql` follow [SemVer 2.0.0](https://semver.org/) and the K ecosystem versioning policy.

## [0.1.2] - 2026-12-20

### Changed
- Achieved **100.00% E2E `.k` source-line coverage** (28/28 executable lines via `clang --coverage` + `llvm-cov`).
- Added complete bilingual documentation (`README.md` in English + `README.zh-CN.md` in Simplified Chinese) under the MIT License.
- Re-verified `k task ci`, dual-bound TLC 1.7.4 formal proofs, source mutation counterexample, and consumer SemVer installation on K `>=0.8.5`.

## [0.1.1] - 2026-12-20

### Fixed
- Scoped internal module namespace to `sql_libsql_core` (`internal/sql_libsql_core.k`) to guarantee collision-free multi-package imports across the 2,020-library K ecosystem.
- Re-verified `k task ci`, dual-bound TLC 1.7.4, source mutation witness, and consumer SemVer `^0.1.0` resolution.

## [0.1.0] - 2026-12-20

### Added
- Pure-K implementation of `sql_libsql` (远程嵌入式数据库) on K `>=0.8.5`.
- Clean modular layout (`sql_libsql.k` facade + `internal/` core).
- End-to-end test (`tests/e2e.k`), finite-domain oracle (`verification/model.k`), dual-bound TLC 1.7.4 verification, and mutation counterexample.
- Declarative `k.kcl` + `k.lock` package manifest with `tasks` and SemVer tag `v0.1.0`.
