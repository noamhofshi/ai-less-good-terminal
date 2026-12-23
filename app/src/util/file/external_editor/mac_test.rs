use super::is_terminal_bundle;

#[test]
fn is_terminal_bundle_recognises_upstream_and_fork() {
    assert!(is_terminal_bundle("dev.warp.Warp"));
    assert!(is_terminal_bundle("dev.warp.WarpDev"));
    assert!(is_terminal_bundle("dev.warp.WarpPreview"));
    assert!(is_terminal_bundle("dev.warp.WarpOss"));
    assert!(is_terminal_bundle("dev.warp-lite.WarpLite"));
    assert!(is_terminal_bundle("dev.goodterminal.GoodTerminal"));
}

#[test]
fn is_terminal_bundle_rejects_other_apps() {
    assert!(!is_terminal_bundle("com.microsoft.VSCode"));
    assert!(!is_terminal_bundle("com.apple.TextEdit"));
    assert!(!is_terminal_bundle("dev.zed.Zed"));
    assert!(!is_terminal_bundle("invalid"));
    assert!(!is_terminal_bundle(""));
}
