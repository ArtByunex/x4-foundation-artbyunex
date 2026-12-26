local customCompatibilities = {
    { tag = "flux",    colorKey = "equipment_comp_flux",    fallback = { r = 50,  g = 220, b = 80,  a = 255 } },
    { tag = "quantum", colorKey = "equipment_comp_quantum", fallback = { r = 0,   g = 190, b = 255, a = 255 } },
}

local function applyCustomColors()
if not (Helper and Helper.equipmentCompatibilities) then
    return
    end

    for _, item in ipairs(customCompatibilities) do
        local compColor = (Color and Color[item.colorKey]) or item.fallback
        local found = false

        for _, entry in ipairs(Helper.equipmentCompatibilities) do
            if entry.tag == item.tag then
                entry.color = compColor
                found = true
                break
                end
                end

                if not found then
                    table.insert(Helper.equipmentCompatibilities, {
                        tag = item.tag,
                        color = compColor
                    })
                    end
                    end
                    end

                    applyCustomColors()

                    local function setupHooks()
                    if not Menus then
                        return
                        end

                        for _, menu in ipairs(Menus) do
                            if (menu.name == "ShipConfigurationMenu" or menu.name == "EncyclopediaMenu") and not menu.trcPatched then
                                menu.trcPatched = true
                                local origDisplay = menu.display
                                menu.display = function(...)
                                applyCustomColors()
                                if origDisplay then
                                    return origDisplay(...)
                                    end
                                    end
                                    end
                                    end
                                    end

                                    setupHooks()

-- Фикс ванильного бага технической плашки оборудования в конструкторе корабля.
-- В групповых режимах (турели, щиты) Helper.createEquipmentInfoContext читает
-- строку «Совместимость» как menu.slots[семейство][menu.currentSlot], хотя массив
-- menu.slots индексируется по порядку соединений компонента, а menu.currentSlot —
-- это индекс группы в отсортированном списке menu.groups. Из-за подмены индексов
-- теги берутся у чужого слота, и если семья товара не совпадает с семьёй этого
-- слота, склейка строки падает с ошибкой Lua и плашка не отображается вовсе.
-- Патч подменяет запись массива на совместимости текущей группы, вызывает
-- оригинальную функцию и восстанавливает массив.
local function setupEquipmentInfoFix()
    if not (Helper and Helper.createEquipmentInfoContext and Helper.findUpgradeType) then
        return
    end
    if Helper.trcEquipmentInfoFixed then
        return
    end
    Helper.trcEquipmentInfoFixed = true

    local origInfoContext = Helper.createEquipmentInfoContext

    Helper.createEquipmentInfoContext = function(menu, frame, object, objectmacro, upgradeplan)
        local substitution = nil

        if menu and menu.groups and menu.currentSlot and menu.groups[menu.currentSlot] then
            local data = menu.equipmentData and (menu.equipmentData.mouse or menu.equipmentData.keyboard)
            if data then
                local upgradetype = Helper.findUpgradeType(data.type)
                if upgradetype and upgradetype.supertype == "group" then
                    local grouptype = upgradetype.grouptype
                    local groupentry = menu.groups[menu.currentSlot][grouptype]
                    if groupentry and menu.slots and type(menu.slots[grouptype]) == "table" then
                        local saved = menu.slots[grouptype][menu.currentSlot]
                        menu.slots[grouptype][menu.currentSlot] = { compatibilities = groupentry.compatibilities }
                        substitution = { grouptype = grouptype, index = menu.currentSlot, saved = saved }
                    end
                end
            end
        end

        local ok, result = pcall(origInfoContext, menu, frame, object, objectmacro, upgradeplan)

        if substitution then
            if substitution.saved ~= nil then
                menu.slots[substitution.grouptype][substitution.index] = substitution.saved
            else
                menu.slots[substitution.grouptype][substitution.index] = nil
            end
        end

        if ok then
            return result
        end
        return nil
    end
end

setupEquipmentInfoFix()
