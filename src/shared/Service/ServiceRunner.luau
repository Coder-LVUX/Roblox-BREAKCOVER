--!strict

export type Service = {
	Name: string,
	Dependencies: { string }?,
	Init: (self: any, context: any) -> (),
	Start: (self: any) -> (),
	Destroy: (self: any) -> (),
}

local ServiceRunner = {}
ServiceRunner.__index = ServiceRunner

export type Runner = typeof(setmetatable(
	{} :: {
		services: { [string]: Service },
		ordered: { Service },
		initialized: { Service },
		started: boolean,
	},
	ServiceRunner
))

local function resolveOrder(services: { [string]: Service }): { Service }
	local ordered = {}
	local visiting: { [string]: boolean } = {}
	local visited: { [string]: boolean } = {}

	local function visit(name: string)
		if visiting[name] then
			error(`Circular service dependency detected at {name}`, 3)
		end
		if visited[name] then
			return
		end
		local service = services[name]
		if not service then
			error(`Unknown service dependency: {name}`, 3)
		end
		visiting[name] = true
		for _, dependency in service.Dependencies or {} do
			visit(dependency)
		end
		visiting[name] = nil
		visited[name] = true
		table.insert(ordered, service)
	end

	local names = {}
	for name in services do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		visit(name)
	end
	return ordered
end

function ServiceRunner.new(serviceList: { Service }): Runner
	local services = {}
	for _, service in serviceList do
		assert(service.Name ~= "", "Service.Name cannot be empty")
		assert(services[service.Name] == nil, `Duplicate service: {service.Name}`)
		services[service.Name] = service
	end
	return setmetatable({
		services = services,
		ordered = resolveOrder(services),
		initialized = {},
		started = false,
	}, ServiceRunner) :: Runner
end

function ServiceRunner.GetService(self: Runner, name: string): Service
	local service = self.services[name]
	assert(service, `Unknown service: {name}`)
	return service
end

function ServiceRunner.Destroy(self: Runner)
	for index = #self.initialized, 1, -1 do
		local service = self.initialized[index]
		local ok, message = pcall(function()
			service:Destroy()
		end)
		if not ok then
			warn(`Failed to destroy {service.Name}: {message}`)
		end
	end
	table.clear(self.initialized)
	self.started = false
end

function ServiceRunner.Run(self: Runner)
	assert(not self.started and #self.initialized == 0, "ServiceRunner can only run once before Destroy")
	local context = {
		GetService = function(_: any, name: string): Service
			return self:GetService(name)
		end,
	}

	for _, service in self.ordered do
		local ok, message = pcall(function()
			service:Init(context)
		end)
		if not ok then
			self:Destroy()
			error(`Failed to initialize {service.Name}: {message}`, 2)
		end
		table.insert(self.initialized, service)
	end

	-- Start only after every service initialized successfully.
	for _, service in self.ordered do
		local ok, message = pcall(function()
			service:Start()
		end)
		if not ok then
			self:Destroy()
			error(`Failed to start {service.Name}: {message}`, 2)
		end
	end
	self.started = true
end

return table.freeze(ServiceRunner)
