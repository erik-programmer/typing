local http = require("socket.http")
local json = require("dkjson")
local binser = require("binser")

math.randomseed(os.time())
print("Enter your name")
local name = io.read()
local records = binser.readFile("records.dat")[1]
local user_records = { words = {}, letters = {}, name = name }
local user_was_found = false
for index, record in ipairs(records) do
    if record.name == name then
        user_records = record
        user_was_found = true
    end
end
if user_was_found == false then
    table.insert(records, user_records)
end
local function train_letters()
    local start = os.time()
    --print("How many letters do you want to train")
    local letters = 3 --io.read("*n")
    --io.read("*l")
    local right = 0
    local results = {}
    for i = 1, letters do
        for index, value in ipairs(results) do
            io.write(value)
        end
        for i2 = 1, letters - #results do
            io.write("?")
        end

        print()
        local letter = string.char(math.random(97, 122))
        print(letter)
        local choise = io.read()
        if letter == choise then
            right = right + 1
            table.insert(results, "+")
        else
            table.insert(results, "-")
        end
    end
    for index, value in ipairs(results) do
        io.write(value)
    end
    local end2 = os.time()
    print()
    print("You spent " .. end2 - start .. " sec")
    print("You got right " .. right .. " out of " .. letters)
    table.insert(user_records.letters, { time = end2 - start, when = os.date() })
    binser.writeFile("records.dat", records)
end

local function train_words()
    local start = os.time()
    --print("How many words do you want to train")
    local n_words = 3 --io.read("*n")
    --io.read("*l")
    if n_words > 10 then
        print("Your number " .. n_words .. " is bigger than ten")
        return
    end
    local response = http.request("https://random-word-api.herokuapp.com/word?number=" .. n_words)
    local words = json.decode(response)
    local right = 0
    local results = {}
    for i = 1, #words do
        for index, value in ipairs(results) do
            io.write(value)
        end
        for i2 = 1, #words - #results do
            io.write("?")
        end
        print()
        print(words[i])
        local choise = io.read()
        if words[i] == choise then
            right = right + 1
            table.insert(results, "+")
        else
            table.insert(results, "-")
            if string.len(choise) == string.len(words[i]) then
                for i2 = 1, string.len(choise) do
                    if string.sub(choise, i2, i2) ~= string.sub(words[i], i2, i2) then
                        print("Expected " .. string.sub(words[i], i2, i2) .. ", got " .. string.sub(choise, i2, i2))
                    end
                end
            else
                print("Strings have different length")
            end
        end
    end
    for index, value in ipairs(results) do
        io.write(value)
    end
    local end2 = os.time()
    print()
    print("You spent " .. end2 - start .. " sec")
    print("You got right " .. right .. " out of " .. #words)
    table.insert(user_records.words, { time = end2 - start, when = os.date() })
    binser.writeFile("records.dat", records)
end


table.sort(user_records.letters, function(e1, e2)
    return e1.time < e2.time
end)

table.sort(user_records.words, function(e1, e2)
    return e1.time < e2.time
end)

print("Letters records")
for index, value in ipairs(user_records.letters) do
    if index < 6 then
        print(value.time .. " on " .. value.when)
    end
end


print("Words records")
for index, value in ipairs(user_records.words) do
    if index < 6 then
        print(value.time .. " on " .. value.when)
    end
end



print("Do you want to train letters(1) or words(2)")
local train = io.read("*n")
io.read("*l")

if train == 1 then
    train_letters()
end
if train == 2 then
    train_words()
end
