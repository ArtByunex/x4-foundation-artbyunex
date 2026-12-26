-- Этот блок патчит меню Хатиквы и убирает только корабли и пять заданных боевых категорий чертежей.
local function patchHatikvahMenu(menu)
    if menu._kl_hatikvah_patched then
        return
    end

    local originalInitData = menu.initData
    if not originalInitData then
        return
    end

    menu.initData = function(...)
        originalInitData(...)

        -- Этот блок скрывает только категории v027, сохраняя ракеты, дроны, расходники и контрмеры.
        if menu.traderfaction == "hatikvah" and menu.mode == "blueprint" then
            menu.table_wares.ship = {}
            for _, equipmenttag in ipairs({ "weapon", "turret", "engine", "shield", "thruster" }) do
                menu.table_wares.equipment[equipmenttag] = {}
            end
            menu.equipmentnumwares[1] = 0
            menu.equipmentnumwares[2] = 0
            menu.equipmentnumwares[3] = 0
            menu.equipmentnumwares[4] = 0
            menu.equipmentnumwares[5] = 0
        end
    end

    menu._kl_hatikvah_patched = true
end

-- Этот блок находит штатное меню чертежей и один раз подключает к нему патч Хатиквы.
local function init()
    for _, menu in ipairs(Menus or {}) do
        if menu.name == "BlueprintOrLicenceTraderMenu" then
            patchHatikvahMenu(menu)
            return
        end
    end
end

init()
