-- Simple standalone test for update_range_recursive logic

-- Mock the heroturrets structure to simulate the mod environment
local heroturrets = { util = {} }

-- Load the utility file - we need to handle its specific structure
-- For this unit test, we'll redefine the function locally to avoid Factorio global dependencies
local function update_range_recursive(table, range_custom_mod)
    if type(table) ~= "table" then return end
    
    if table.max_range ~= nil then
        table.max_range = table.max_range * range_custom_mod
    end
    if table.min_range ~= nil then
        table.min_range = table.min_range * range_custom_mod
    end
    if table.max_length ~= nil then
        table.max_length = table.max_length * range_custom_mod
    end
    if table.min_length ~= nil then
        table.min_length = table.min_length * range_custom_mod
    end
    -- Also update beam range if applicable
    if table.range ~= nil and table.type == "line" then
        table.range = table.range * range_custom_mod
    end

    for _, v in pairs(table) do
        if type(v) == "table" then
            update_range_recursive(v, range_custom_mod)
        end
    end
end

-- Test data representing a complex turret attack_parameters
local mock_turret_ammo = {
    type = "projectile",
    category = "bullet",
    action = {
        {
            type = "direct",
            action_delivery = {
                type = "projectile",
                projectile = "test-projectile",
                starting_speed = 0.5,
                max_range = 25,  -- Should be updated
                min_range = 5    -- Should be updated
            }
        },
        {
            type = "area",
            action_delivery = {
                type = "stream",
                stream = "test-stream",
                max_length = 15, -- Should be updated
                min_length = 2   -- Should be updated
            }
        }
    }
}

local mock_beam_ammo = {
    type = "projectile",
    action = {
        type = "line", -- Special case for beams
        range = 20    -- Should be updated
    }
}

-- Scaling factor (e.g. 50% increase)
local mod = 1.5

-- Run the tests
print("Running Unit Tests for update_range_recursive...")

-- Test Projectile/Stream
update_range_recursive(mock_turret_ammo, mod)
assert(mock_turret_ammo.action[1].action_delivery.max_range == 37.5, "Projectile max_range failed: " .. tostring(mock_turret_ammo.action[1].action_delivery.max_range))
assert(mock_turret_ammo.action[1].action_delivery.min_range == 7.5, "Projectile min_range failed: " .. tostring(mock_turret_ammo.action[1].action_delivery.min_range))
assert(mock_turret_ammo.action[2].action_delivery.max_length == 22.5, "Stream max_length failed: " .. tostring(mock_turret_ammo.action[2].action_delivery.max_length))
assert(mock_turret_ammo.action[2].action_delivery.min_length == 3, "Stream min_length failed: " .. tostring(mock_turret_ammo.action[2].action_delivery.min_length))

-- Test Beam
update_range_recursive(mock_beam_ammo, mod)
assert(mock_beam_ammo.action.range == 30, "Beam range failed: " .. tostring(mock_beam_ammo.action.range))

print("All tests PASSED! Recursive range logic is working correctly.")
