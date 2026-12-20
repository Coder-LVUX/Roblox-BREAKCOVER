--!strict

export type ServiceContext = {
	GetService: (self: ServiceContext, name: string) -> Service,
}

export type Service = {
	Name: string,
	Dependencies: { string }?,
	Init: (self: Service, context: ServiceContext) -> (),
	Start: (self: Service) -> (),
	Destroy: (self: Service) -> (),
}

return table.freeze({})
