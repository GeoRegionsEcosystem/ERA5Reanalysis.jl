function add(
    evar :: SingleCustom;
    path :: AbstractString = dirname(evar.path),
    check   :: Bool = true,
    verbose :: Bool = false
)
    
    check && if isSingleID(evar.ID,path=path,throw=false)
        error("$(modulelog()) - The SingleVariable \"$(evar.ID)\" has already been defined,please use another identifier.")
    elseif verbose
        @info "$(modulelog()) - Adding the SingleVariable \"$(evar.ID)\" to the list."
        flush(stderr)
    end

    open(joinpath(path,"singlecustom.txt"),"a") do io
        write(io,"$(evar.ID),$(evar.name),$(evar.units),false,false,false,$(evar.long),$(evar.ID),missing,missing\n")
    end

end

function add(
    evar :: PressureCustom;
    path :: AbstractString = dirname(evar.path),
    check   :: Bool = true,
    verbose :: Bool = false
)
    
    check && if isPressureID(evar.ID,path=path,throw=false)
        error("$(modulelog()) - The PressureVariable \"$(evar.ID)\" has already been defined,please use another identifier.")
    elseif verbose
        @info "$(modulelog()) - Adding the PressureVariable \"$(evar.ID)\" to the list."
        flush(stderr)
    end

    open(joinpath(path,"pressurecustom.txt"),"a") do io
        write(io,"$(evar.ID),$(replace(evar.name," ($(evar.hPa) hPa)"=>"")),$(evar.units),false,false,false,$(evar.long),$(evar.ID),missing,missing\n")
    end

end

function overwrite(
    evar :: SingleCustom;
    path :: AbstractString = dirname(evar.path),
    throw   :: Bool = false,
    verbose :: Bool = false
)

    if verbose
        @info "$(modulelog()) - Overwriting information on the SingleVariable \"$(evar.ID)\"."
        flush(stderr)
    end

    rmSingleID(evar.ID,path=path,throw=throw)
    add(evar,path=path,check=false,verbose=verbose)

end

function overwrite(
    evar :: PressureCustom;
    path :: AbstractString = dirname(evar.path),
    throw   :: Bool = false,
    verbose :: Bool = false
)

    if verbose
        @info "$(modulelog()) - Overwriting information on the PressureVariable \"$(evar.ID)\"."
        flush(stderr)
    end

    rmPressureID(evar.ID,path=path,throw=throw)
    add(evar,path=path,check=false,verbose=verbose)

end