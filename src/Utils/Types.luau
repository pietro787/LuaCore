--!strict
type Context = "SERVER"|"CLIENT"|"SHARED"
export type Component<T> = {
    OnInit:(() -> ())?,
    OnStart:(() -> ())?,
    OnDestroy:(() -> ())?,
    Instance:T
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

export type ComponentSetup = {
    new:() -> (ComponentSetup),
    IsA:(ComponentSetup, className:string) -> (ComponentSetup),
    Context:(ComponentSetup, side:Context) -> (ComponentSetup),
    Extend:(ComponentSetup, class:string) -> (ComponentSetup),
    Create:(ComponentSetup) -> (Component<Instance>),
    Extension:(ComponentSetup) -> (ComponentSetup),
    
    ParentClass:string,
    ClassTypes:{string},
    Environment:Context,
    IsExtension:boolean,
    __finished:boolean,
    __callback:(() -> (Component<Instance>))?,
    __index:ComponentSetup
} 

return {}