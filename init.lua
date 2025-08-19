function stringify(d)
    local t = type(d)

    if (t == "nil" or
        t == "function" or
        t == "userdata" or
        t == "thread")
    then return { "nil" } end

    if (t == "string") then
        d = d:gsub("\n", "\\n")
             :gsub("\t", "\\t")
             :gsub("\r", "\\r")
             :gsub("\b", "\\b")
             :gsub("\f", "\\f")
             :gsub("\v", "\\v")
             :gsub("\\", "\\\\")
             :gsub("\"", "\\\"")
             :gsub("\'", "\\\'")
             :gsub("\a", "\\a")
        return { "\""..d.."\"" }
    end

    if (t ~= "table") then return { tostring(d) } end

    local lines = { "{" }
    for k, v in pairs(d) do
        local sub_lines = stringify(v)
        sub_lines[1] = "["..stringify(k)[1].."] = "..sub_lines[1]
        sub_lines[#sub_lines] = sub_lines[#sub_lines]..","
        str_leftpadappend(sub_lines, lines)
    end
    lines[#lines+1] = "}"

    return lines
end

function str_convertlines(lines)
    if (#lines == 0) then return "" end
    if (#lines == 1) then return lines[1] end

    local text = lines[1]    
    for i = 2,#lines do
        text = text.."\n"..lines[i]
    end

    return text
end

function str_leftpadappend(lines, dest)
    for i = 1,#lines do
        dest[#dest+1] = "    "..lines[i]
    end
end

minetest.register_tool("metadata_inspector:inspector", {
    description = "Metadata Inspector",
    wield_image = "metadata_inspector_inspector.png",
    inventory_image = "metadata_inspector_inspector.png",
    
    on_use = function(itemstack, user, pointed)
        if pointed.type ~= "node" then return itemstack end
        
        pos = pointed.under
        node = minetest.get_node(pos)
        
        local formspec =
            "size[8,6]" ..
            "textarea[0.25,0;8,7;view;" .. minetest.formspec_escape(node.name ..
                " @ " .. minetest.pos_to_string(pos) .. " [Warning: may not be fully escaped]") .. ";" .. minetest.formspec_escape(
                str_convertlines(stringify(minetest.get_meta(pos):to_table()))) .. "]"
        
        minetest.show_formspec(user:get_player_name(), "yourmod:tool_formspec", formspec)
        
        return itemstack
    end,
})
