
-- combinator base sdxqcz
combinators = {
	["s"] = {"s"},
	["d"] = {"d"},
	["x"] = {"x"},
	["q"] = {"q"},
	["c"] = {"c"},
	["z"] = {"z"}
}

function chr(v)
	return string.char(v)
end
function ascii(c)
	return string.byte(c, 1)
end

function combinator(c)
	return combinators[c]
end

function parameter(c)
	return c:byte(1) - ascii("A")
end

function format_string_arrows(str, ...arrows)
	local line2 = {}
	for i = 1,#str do 
		line2[i] = ascii(" ")
	end
	for i,v in ipairs(arrows) do
		line2[v] = ascii("^")
	end
	return str.."\n"..string.char(table.unpack(line2))
end

local function do_parse(str, i)
	local i = i or 1
	local tree = {}
	while i <= #str do
		local c = str:sub(i,i)
		print("iter str:sub("..i..")="..c)
		if c == '[' then
			local subtree, j = do_parse(str, i+1)
			print(format_string_arrows(str, i, j))
			print("subtree idx "..i.." to "..j)
			i = j
			table.insert(tree, subtree)
		elseif c == ']' then
			return tree, i
		elseif c:match("[sdxqcz]") then
			print(format_string_arrows(str, i))
			print("combinator("..c..")")
			table.insert(tree, combinator(c))
		elseif c:match("[A-Z]") then
			print(format_string_arrows(str, i))
			print("parameter("..c..") => "..parameter(c))
			table.insert(tree, parameter(c))
		elseif c:match("%s") then
			-- ignore whitespace
		else -- errors
			error("invalid character '" .. c .. "'")
		end
		i = i + 1
	end
	return tree, i
end

function parse(str)
	local tree, l = do_parse(str)
	if l ~= #str+1 then
		error("found ']' at index "..l.." before end of string")
	end
	return tree
end