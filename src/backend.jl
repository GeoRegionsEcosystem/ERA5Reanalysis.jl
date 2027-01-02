## DateString Aliasing
yrmo2dir(date::TimeType) = Dates.format(date,dateformat"yyyy/mm")
yrmo2str(date::TimeType) = Dates.format(date,dateformat"yyyymm")
yr2str(date::TimeType)   = Dates.format(date,dateformat"yyyy")
ymd2str(date::TimeType)  = Dates.format(date,dateformat"yyyymmdd")

function nanmean(
    data :: AbstractArray,
    dNaN :: AbstractArray
)
    nNaN = length(dNaN)
    for iNaN in 1 : nNaN
        dNaN[iNaN] = !isnan(data[iNaN])
    end
    dataii = @view data[dNaN]
    if !isempty(dataii); return mean(dataii); else; return NaN; end
end

function nanmean(
    data :: AbstractArray,
    dNaN :: AbstractArray,
    wgts :: AbstractArray,
)
    nNaN = length(dNaN)
    for iNaN in 1 : nNaN
        dNaN[iNaN] = !isnan(data[iNaN])
    end
    dataii = view(data,dNaN) .* view(wgts,dNaN)
    wgtsii = view(wgts,dNaN)
    if !isempty(dataii); return sum(dataii) / sum(wgtsii); else; return NaN; end
end

function nansum(
    data :: AbstractArray,
    dNaN :: AbstractArray
)
    nNaN = length(dNaN)
    for iNaN in 1 : nNaN
        dNaN[iNaN] = !isnan(data[iNaN])
    end
    dataii = @view data[dNaN]
    if !isempty(dataii); return sum(dataii); else; return NaN; end
end

ntimesteps(     :: ERA5Hourly)  = 31 * 24
ntimesteps(     :: ERA5Daily)   = 31
ntimesteps(e5ds :: ERA5Monthly) = if e5ds.hours; return 12 * 24; else; return 12 end

function unit2string(eunit :: Unitful.Units)

    str = sprint(show,eunit,context = :fancy_exponent => false)

    # (0 - 1) is dropped when combined with any other unit
    stripped = join(split(replace(str,r"\(0 - 1\)(\^-?\d+)?"=>""))," ")
    if !isempty(stripped); str = stripped end

    # A ratio multiplied by a unit of mass is shortened (e.g. kgkg * kg/m^3 is written as
    # kg m**-3), but is otherwise kept, as in the moisture flux kg kg**-1 m s**-1
    stripped = join(split(replace(str,r"(kg/kg|m³/m³|m²/m²)(\^-?\d+)?"=>""))," ")
    if occursin(r"(^| )(n|μ|m|k)?g($|\^| )",stripped); str = stripped end

    str = replace(str,r"(kg|m³|m²)/\1(\^-?\d+)?" => ratio2string)
    str = replace(str,"^"=>"**",r"°(?![CF])"=>"degrees","°C"=>"degC","°F"=>"degF")
    str = str in ("","NoUnits") ? "dimensionless" : str

    return str

end

# Writes a ratio unit from ERA5Units (e.g. "kg/kg", "m³/m³^2") in the form used in the variable tables
function ratio2string(ustr :: AbstractString)

    parts = split(ustr,"^")
    n = length(parts) == 1 ? 1 : parse(Int,parts[2])
    base,order = Dict("kg"=>("kg",1), "m³"=>("m",3), "m²"=>("m",2))[first(split(parts[1],"/"))]
    power(p) = p == 1 ? base : "$(base)**$(p)"

    return "$(power(order*n)) $(power(-order*n))"

end

function string2unit(ustr :: AbstractString)

    units = ustr
    try
        units = uparse(replace(
            ustr,
            "kg kg**-1"=>"kgkg", "kg/kg"=>"kgkg", "m**3 m**-3"=>"m3m3", "m**2 m**-2"=>"m2m2",
            "(0 - 1)"=>"frac01", "dimensionless"=>"NoUnits", "**"=>"^", " "=>"*",
            "%"=>"percent", "radians"=>"rad", r"degrees|deg(?=[CF])"=>"°"
        ), unit_context = [Unitful,ERA5Units])
    catch
        units = String(ustr)
    end

    return units

end