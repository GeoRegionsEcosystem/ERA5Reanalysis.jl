"""
    rmSingle( ID :: AbstractString ) -> nothing

Remove the Single-Level Variable with the ID `ID` from the lists.

Arguments
=========

- `RegID` : The keyword ID that will be used to identify the Single-Level Variable that is to be removed
"""
function rmSingleID(
    ID :: AbstractString;
    path  :: AbstractString = pwd(),
    throw :: Bool = false,
    verbose :: Bool = false
)

    if isSingleID(ID,path=path,throw=false)
        rm(SingleVariable(ID,path=path))
        if verbose
            @info "$(modulelog()) - Successfully removed the Single-Level variable defined by \"$(ID)\""
            flush(stderr)
        end
    else
        if throw
            error("$(modulelog()) - No Single-Level variable defined by \"$(ID)\" exists, please make sure you specified the correct variable ID")
        else
            @warn "$(modulelog()) - No Single-Level variable defined by \"$(ID)\" exists, please make sure you specified the correct variable ID"
            flush(stderr)
        end
    end

    return nothing

end

"""
    rmPressure( ID :: AbstractString ) -> nothing

Remove the Pressure-Level Variable with the ID `ID` from the lists.

Arguments
=========

- `RegID` : The keyword ID that will be used to identify the Pressure-Level Variable that is to be removed
"""
function rmPressureID(
    ID :: AbstractString;
    path  :: AbstractString = pwd(),
    throw :: Bool = false,
    verbose :: Bool = false
)

    if isPressureID(ID,path=path,throw=false)
        rm(PressureVariable(ID,path=path))
        if verbose
            @info "$(modulelog()) - Successfully removed the Pressure-Level variable defined by \"$(ID)\""
            flush(stderr)
        end
    else
        if throw
            error("$(modulelog()) - No Pressure-Level variable defined by \"$(ID)\" exists, please make sure you specified the correct variable ID")
        else
            @warn "$(modulelog()) - No Pressure-Level variable defined by \"$(ID)\" exists, please make sure you specified the correct variable ID"
            flush(stderr)
        end
    end

    return nothing

end

function rm(
    :: Union{SingleVariable,PressureVariable};
    path :: AbstractString = pwd()
)

    error("$(modulelog()) - Variables of the types SingleVariable and PressureVariable cannot be removed")

    return nothing

end

function rm(
    evar :: SingleCustom
)

    fid = evar.path
    tid = tempname(dirname(fid))
    flines = readlines(fid)
    nlines = length(flines)

    open(tid,"w") do io
        for iline = 1 : nlines
            if !startswith(flines[iline],"$(evar.ID),")
                write(io,"$(flines[iline])\n")
            end
        end
    end

    mv(tid,fid,force=true)

    return nothing

end

function rm(
    evar :: PressureCustom
)

    fid = evar.path
    tid = tempname(dirname(fid))
    flines = readlines(fid)
    nlines = length(flines)

    open(tid,"w") do io
        for iline = 1 : nlines
            if !startswith(flines[iline],"$(evar.ID),")
                write(io,"$(flines[iline])\n")
            end
        end
    end

    mv(tid,fid,force=true)

    return nothing

end