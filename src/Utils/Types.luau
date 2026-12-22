--!strict
type Context = "SERVER"|"CLIENT"|"SHARED"
export type Component<T, P> = {
    Instance:T,
	[string]:(Component<T, P>) -> ()
} & P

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

export type TypedSetup<T> = {
	IsA:<S>(S, className:keyof<Instances>) -> (S),
    Context:<S>(S, side:Context) -> (TypedSetup<T>),
    Extend:<S>(S, class:string) -> (TypedSetup<T>),
    Create:<P, S>(S, props:P) -> (Component<T, P>),
    Extension:<S>(S) -> (S),
}

export type ComponentSetup<T> = {
    new:() -> (ComponentSetup<T>),
    IsA:<I>(ComponentSetup<T>, className:I & keyof<Instances>) -> (TypedSetup<index<Instances, I>>),
    Context:(ComponentSetup<T>, side:Context) -> (ComponentSetup<T>),
    Extend:(ComponentSetup<T>, class:string) -> (ComponentSetup<T>),
    Create:<P>(ComponentSetup<T>, props:P) -> (Component<T, P>),
    Extension:(ComponentSetup<T>) -> (ComponentSetup<T>),
    
    ParentClass:string,
    ClassTypes:{string},
    Environment:Context,
    IsExtension:boolean,
    __finished:boolean,
    __callback:(() -> (Component<T, {}>))?,
    __index:ComponentSetup<T>
} 

return {}