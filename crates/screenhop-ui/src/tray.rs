//! Windows tray commands use the same guarded callbacks as the main switch window.

use screenhop_ui::{AppWindow, TrayIcon};
use slint::{CloseRequestResponse, ComponentHandle, Model};

fn can_switch(app: &AppWindow) -> bool {
    app.get_screen() == 0 && app.get_ready() && app.get_pending_source() < 0
}

fn quit() {
    let _ = slint::quit_event_loop();
}

pub fn install(app: &AppWindow) -> Result<TrayIcon, slint::PlatformError> {
    let tray = TrayIcon::new()?;

    // Slint tracks reads made by pure callbacks, including reads of the other
    // component. This keeps menu labels tied to saved names, never edit drafts.
    let window = app.as_weak();
    tray.on_status(move || {
        window
            .upgrade()
            .map(|app| app.get_status_text())
            .unwrap_or_default()
    });
    let window = app.as_weak();
    tray.on_source_title(move |index| {
        let slot = if index == 0 { "A" } else { "B" };
        let Some(app) = window.upgrade() else {
            return Default::default();
        };
        let Some(source) = app.get_sources().row_data(index as usize) else {
            return format!("Source {slot}").into();
        };
        // A single ampersand is a mnemonic prefix in a native Windows menu.
        let label = source.label.as_str().replace('&', "&&");
        format!("Switch to {slot} · {label}").into()
    });
    let window = app.as_weak();
    tray.on_can_switch(move || window.upgrade().as_ref().is_some_and(can_switch));
    let window = app.as_weak();
    tray.on_switch_source(move |index| {
        // A native menu can outlive the state in which it was opened.
        if let Some(app) = window.upgrade().filter(can_switch) {
            app.invoke_switch_source(index);
        }
    });

    let window = app.as_weak();
    tray.on_show_window(move || {
        if let Some(app) = window.upgrade() {
            if let Err(error) = app.show() {
                eprintln!("screen-hop: could not show the window: {error}");
                return;
            }
            app.window().set_minimized(false);
        }
    });
    tray.on_quit(quit);
    tray.show()?;

    let window = app.as_weak();
    app.on_hide_to_tray(move || {
        if let Some(app) = window.upgrade() {
            if let Err(error) = app.hide() {
                eprintln!("screen-hop: could not hide the window: {error}");
            }
        }
    });
    // Only the dedicated hide action leaves the tray running. The title-bar X
    // and Alt+F4 still close the app, even though the tray keeps Slint alive.
    app.window().on_close_requested(|| {
        quit();
        CloseRequestResponse::HideWindow
    });
    Ok(tray)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{cell::Cell, rc::Rc};

    // Requires an interactive Windows session. No worker or real monitor is involved.
    #[test]
    #[ignore = "creates a temporary native window and tray icon"]
    fn tray_smoke() {
        let app = AppWindow::new().unwrap();
        let requested = Rc::new(Cell::new(-1));
        let captured = Rc::clone(&requested);
        app.on_switch_source(move |index| captured.set(index));
        let tray = install(&app).unwrap();
        app.show().unwrap();
        app.invoke_hide_to_tray();
        assert!(!app.window().is_visible());
        tray.invoke_show_window();
        assert!(app.window().is_visible());
        assert!(tray.invoke_source_title(1).contains("Laptop"));
        app.set_screen(1);
        tray.invoke_switch_source(1);
        app.set_screen(0);
        app.set_pending_source(0);
        tray.invoke_switch_source(1);
        assert_eq!(requested.get(), -1);
        app.set_pending_source(-1);
        tray.invoke_switch_source(1);
        assert_eq!(requested.get(), 1);
        tray.hide().unwrap();
        app.hide().unwrap();
    }
}
