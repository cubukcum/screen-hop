# MCCS database compatibility patch

This is the MIT-licensed [mccs-db 0.1.3](https://crates.io/crates/mccs-db/0.1.3)
source and data from upstream revision `ea4c48f4badd13e747c3ad5a05e23e500fcd62d0`.
The license is in [COPYING](COPYING).

`ddc-hi 0.4.1` requires the 0.1 series. Its upstream manifest pins a YAML parser
affected by [RUSTSEC-2018-0005](https://rustsec.org/advisories/RUSTSEC-2018-0005.html).
The local manifest uses the pure Rust `serde-saphyr` deserializer under the original
import name and resolves sibling crates from crates.io.

The version expression parser in `src/version_req.rs` is backported from the same
project's 0.2.0 release (revision `5afb1c0c43f33818b017131d598bf210002aff5d`).
It uses Rust 2021 and nom 7 to avoid the old macro syntax rejected by strict
Rust 1.101 builds. The obsolete nom macro import and formatting hint were removed.
The bundled monitor data remains unchanged. The screenhop-ddc tests load the
database and check the input selector across MCCS versions.

Remove the workspace patch when the driver accepts a patched upstream database.
