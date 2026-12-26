//! Fenêtre vide : vérifie seulement que l'assemblage pour Mac fonctionne avec les outils libres.
use std::ffi::{c_char, c_int, c_void};
#[link(name = "imobiledevice-1.0")]
extern "C" {
    fn idevice_get_device_list(list: *mut *mut *mut c_char, n: *mut c_int) -> c_int;
}
#[link(name = "plist-2.0")]
extern "C" {
    fn plist_new_bool(v: u8) -> *mut c_void;
}
fn main() {
    let (mut l, mut n) = (std::ptr::null_mut(), 0);
    let r = unsafe { (idevice_get_device_list(&mut l, &mut n), plist_new_bool(1).is_null()) };
    println!("bibliothèques chargées : {r:?}, {n} appareil(s)");
    tauri::Builder::default().plugin(tauri_plugin_dialog::init()).run(tauri::generate_context!()).unwrap();
}
