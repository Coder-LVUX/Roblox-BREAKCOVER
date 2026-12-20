--!strict

local passed = 0
local failed = 0

for _, child in script.Parent:GetChildren() do
	if child:IsA("ModuleScript") then
		local ok, testsOrError = pcall(require, child)
		if not ok then
			failed += 1
			warn(`[TEST FAIL] {child.Name} load: {testsOrError}`)
			continue
		end
		for name, test in testsOrError do
			local testOk, message = pcall(test)
			if testOk then
				passed += 1
				print(`[TEST PASS] {child.Name} :: {name}`)
			else
				failed += 1
				warn(`[TEST FAIL] {child.Name} :: {name}: {message}`)
			end
		end
	end
end

print(`[TEST SUMMARY] {passed} passed, {failed} failed`)
assert(failed == 0, `{failed} foundation test(s) failed`)
