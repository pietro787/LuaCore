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

return {}