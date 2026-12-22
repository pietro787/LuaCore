--!strict
type Context = "SERVER"|"CLIENT"|"SHARED"
export type Component<T> = {
    OnInit:((Component<T>) -> ())?,
    OnStart:((Component<T>) -> ())?,
    OnDestroy:((Component<T>) -> ())?,
    Instance:T,
}

export type Network = {
    GenerateOrder:(root:Folder?) -> (),
    SetNetworkRoot:(folder:Folder) -> (), 
    OnStart:(callback:() -> ()) -> ()
}

export type Event = {
    
}

export type Bootloader = {

}

export type Interface = {
    BuildFunction:() -> (),
    ClassType:{}
}

export type ComponentSetup<T> = {
    new:() -> (ComponentSetup<T>),
    IsA:(ComponentSetup<T>, className:string) -> (ComponentSetup<T>),
    Context:(ComponentSetup<T>, side:Context) -> (ComponentSetup<T>),
    Extend:(ComponentSetup<T>, class:string) -> (ComponentSetup<T>),
    Create:(ComponentSetup<T>) -> (Component<T>),
    Extension:(ComponentSetup<T>) -> (ComponentSetup<T>),
    
    ParentClass:string,
    ClassTypes:{string},
    Environment:Context,
    IsExtension:boolean,
    __finished:boolean,
    __callback:(() -> (Component<T>))?,
    __index:ComponentSetup<T>
} 

export type Instances = {
	Instance: Instance,
	PVInstance: PVInstance,
	BasePart: BasePart,
	PartOperation: PartOperation,
	LuaSourceContainer: LuaSourceContainer,
	ValueBase: ValueBase,
	GuiObject: GuiObject,
	GuiButton: GuiButton,
	LayerCollector: LayerCollector,
	Constraint: Constraint,
	JointInstance: JointInstance,
	Light: Light,
	PostEffect: PostEffect,

	Part: Part,
	MeshPart: MeshPart,
	UnionOperation: UnionOperation,
	WedgePart: WedgePart,
	CornerWedgePart: CornerWedgePart,
	TrussPart: TrussPart,
	SpawnLocation: SpawnLocation,
	Seat: Seat,
	VehicleSeat: VehicleSeat,
	Terrain: Terrain,

	Model: Model,
	Folder: Folder,
	Camera: Camera,
	ModuleScript: ModuleScript,

	RemoteEvent: RemoteEvent,
	UnreliableRemoteEvent: UnreliableRemoteEvent,
	RemoteFunction: RemoteFunction,
	BindableEvent: BindableEvent,
	BindableFunction: BindableFunction,

	StringValue: StringValue,
	IntValue: IntValue,
	NumberValue: NumberValue,
	BoolValue: BoolValue,
	ObjectValue: ObjectValue,

	PlayerGui: PlayerGui,
	ScreenGui: ScreenGui,
	BillboardGui: BillboardGui,
	SurfaceGui: SurfaceGui,
	Frame: Frame,
	CanvasGroup: CanvasGroup,
	ScrollingFrame: ScrollingFrame,
	TextLabel: TextLabel,
	TextButton: TextButton,
	TextBox: TextBox,
	ImageLabel: ImageLabel,
	ImageButton: ImageButton,
	ViewportFrame: ViewportFrame,

	UIListLayout: UIListLayout,
	UIGridLayout: UIGridLayout,
	UICorner: UICorner,
	UIStroke: UIStroke,
	UIPadding: UIPadding,
	UIGradient: UIGradient,
	UIScale: UIScale,
	UIAspectRatioConstraint: UIAspectRatioConstraint,
	UISizeConstraint: UISizeConstraint,

	Player: Player,
	Humanoid: Humanoid,
	Animator: Animator,
	Animation: Animation,
	Tool: Tool,
	Accessory: Accessory,

	Attachment: Attachment,
	Weld: Weld,
	WeldConstraint: WeldConstraint,
	Motor6D: Motor6D,
	RigidConstraint: RigidConstraint,
	HingeConstraint: HingeConstraint,
	BallSocketConstraint: BallSocketConstraint,
	RopeConstraint: RopeConstraint,
	SpringConstraint: SpringConstraint,
	PrismaticConstraint: PrismaticConstraint,
	NoCollisionConstraint: NoCollisionConstraint,

	AlignPosition: AlignPosition,
	AlignOrientation: AlignOrientation,
	LinearVelocity: LinearVelocity,
	AngularVelocity: AngularVelocity,
	VectorForce: VectorForce,

	ProximityPrompt: ProximityPrompt,
	ClickDetector: ClickDetector,
	Highlight: Highlight,

	SpecialMesh: SpecialMesh,
	Decal: Decal,
	Texture: Texture,
	SurfaceAppearance: SurfaceAppearance,

	Sound: Sound,
	ParticleEmitter: ParticleEmitter,
	Beam: Beam,
	Trail: Trail,
	PointLight: PointLight,
	SpotLight: SpotLight,
	SurfaceLight: SurfaceLight,

	Atmosphere: Atmosphere,
	Sky: Sky,
	BloomEffect: BloomEffect,
	BlurEffect: BlurEffect,
	ColorCorrectionEffect: ColorCorrectionEffect,
	Fire:Fire,
	Smoke:Smoke,
	BlockMesh:BlockMesh
}

export type function ParaTabela(list: type, instances:type)
	local names = if list:is("union") then list:components() else {list}
	local result = types.unionof()
	local added = 0

	for _, classType in names do
		if not classType:is("singleton") then continue end
		if typeof(classType:value()) ~= "string" then continue end

		local class = instances:readproperty(classType)
		if not class then continue end

		added += 1
		result = types.unionof(result, class)
	end

	if added < 1 then
		result = instances:readproperty(types.singleton("Instance")) :: type
	end

	return result
end

local function criar<T>(lista: {read [number]: T | ""}): ParaTabela<T, Instances>
	return lista :: any
end

return {criar = criar}