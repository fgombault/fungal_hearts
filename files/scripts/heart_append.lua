dofile_once("data/scripts/game_helpers.lua")
dofile_once("data/scripts/lib/utilities.lua")

-- credits to: Conga Lyne, "Fungal Pain"
function do_fungal_shift()
    dofile_once("data/scripts/magic/fungal_shift.lua")
    
    local entity_id    = GetUpdatedEntityID()
    local pos_x, pos_y = EntityGetTransform( entity_id )
    
    SetRandomSeed(pos_x + GameGetFrameNum(), pos_y)
    
    -- spawn random eye particles
    if ( rand(0,1) > 0.5 ) then
        function spawn( x,y )
            EntityLoad( "data/entities/particles/treble_eye.xml", x,y )
        end
    
        local x,y = pos_x + rand(-100,100), pos_y + rand(-80,80)
        local rad = rand(0,30)
    
        spawn(x,y)
        spawn( x + 40 + rad, y + 30 + rad )
        spawn( x - 40 - rad, y + 30 + rad )
    end
    
    -- shift materials
    fungal_shift( entity_id, pos_x, pos_y, true )
end


the_old_item_pickup = item_pickup

function item_pickup(entity_item, entity_who_picked, name)
  local chance = ModSettingGet("fungal_hearts.fungal_hearts_chance")
  local entity_id    = GetUpdatedEntityID()
  local pos_x, pos_y = EntityGetTransform( entity_id )
    
  SetRandomSeed(pos_x, GameGetFrameNum() + pos_y)

  if (chance == nil or math.random() < chance) then
    -- trigger the fungal shift
    do_fungal_shift()

    if (ModSettingGet("fungal_hearts.fungal_hearts_increasing")) then
      
      local damagemodels = EntityGetComponent( entity_who_picked, "DamageModelComponent" )

      local max_hp = 0
      if( damagemodels ~= nil ) then
        for i,damagemodel in ipairs(damagemodels) do
          max_hp = tonumber( ComponentGetValue( damagemodel, "max_hp" ) )
        end
      end

      while max_hp > 150 do
        -- just do more for every 100 points of health
        do_fungal_shift()
        max_hp = max_hp - 100
      end

    end
  end
  
  the_old_item_pickup(entity_item, entity_who_picked, name)
end
