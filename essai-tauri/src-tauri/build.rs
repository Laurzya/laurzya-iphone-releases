fn main() {
    // Mac : bibliothèques préparées par scripts/outils-mac.sh ; tauri_build indique déjà où les trouver dans l'application.
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("macos") {
        println!("cargo:rustc-link-search=native={}/bin/mac/lib", std::env::var("CARGO_MANIFEST_DIR").unwrap());
    }
    tauri_build::build()
}
