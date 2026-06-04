hook.Add("PopulateToolMenu", "SBR_ClientOptions", function()
    spawnmenu.AddToolMenuOption("Utilities", "Sledbuild Redux", "SBR_UI", "UI Units", "", "", function(panel)
        panel:ClearControls()
        panel:Help("Choose the units used by the Sledbuild HUD speedometer and progress readouts.")
        panel:ComboBox("HUD units", "sbr_ui_units", {
            ["Metric (km/h, meters)"] = "metric",
            ["Imperial (mph, feet)"] = "imperial",
            ["Source units"] = "source"
        })
    end)
end)

hook.Add("OnContextMenuOpen", "SBR_ContextHint", function()
    chat.AddText(Color(120, 210, 255), "[Sledbuild] ", color_white, "HUD units are available under Utilities > Sledbuild Redux > UI Units.")
end)
