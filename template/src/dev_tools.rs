use bevy::dev_tools::fps_overlay::FpsOverlayPlugin;
use bevy::prelude::*;

pub(super) fn plugin(app: &mut App) {
    app.add_plugins(FpsOverlayPlugin::default());
}
