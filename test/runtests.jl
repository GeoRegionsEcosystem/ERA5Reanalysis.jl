using ERA5Reanalysis
using Test
using Unitful

const E5 = ERA5Reanalysis

@testset "ERA5Reanalysis.jl" begin

    @testset "ERA5Variable equality" begin
        t2m = SingleVariable("t2m")
        @test t2m == SingleVariable("t2m")
        @test t2m !== SingleVariable("d2m")

        custom(units) = SingleVariable(ID="zzz_test",name="Test",units=units)
        @test custom("m") == custom("km")
        @test !isequal(custom("m"),custom("km"),strict=true)
        @test custom("m") !== custom("s")
        @test custom("~") == custom("~")
        @test custom("~") !== custom("m")
    end

    @testset "unit2string" begin
        @test E5.unit2string(u"K") == "K"
        @test E5.unit2string(u"percent") == "%"
        @test E5.unit2string(NoUnits) == "dimensionless"
        @test E5.unit2string(u"m/s") == "m s**-1"
        @test E5.unit2string(u"°") == "degrees"
        @test E5.unit2string(u"°C") == "degC"

        for u in (u"m/s", u"kg/m^2/s", u"J/kg", u"m^2/s^2", u"percent", u"°", u"°C", u"rad", u"kgkg", u"m3m3", u"m2m2", u"frac01", NoUnits)
            @test E5.string2unit(E5.unit2string(u)) == u
        end
    end

    @testset "readERA5Variables" begin
        for (vtype,VT) in (("SingleCustom",SingleCustom),("PressureCustom",PressureCustom))
            mktempdir() do dir
                fname = joinpath(dir,"variables.txt")
                write(fname,"# $vtype\nzzz_test,Test Name,K,false,false,false,test_long,zzz_test,missing,missing\n")
                evar = only(E5.readERA5Variables(fname))
                @test evar isa VT
                @test evar.ID == "zzz_test"
                @test evar.long == "test_long"
                @test startswith(evar.name,"Test Name")
                @test evar.units == "K"
            end
        end
    end

    @testset "Ratio units" begin
        for ustr in ("kg kg**-1","m**3 m**-3","m**2 m**-2","(0 - 1)","g kg**-1")
            @test E5.unit2string(E5.string2unit(ustr)) == ustr
        end

        q = 0.012u"kgkg"
        @test uconvert(u"g/kg",q) ≈ 12u"g/kg"
        @test uconvert(u"kgkg",12u"g/kg") ≈ q
        @test uconvert(u"kg/m^3",q * 1.2u"kg/m^3") ≈ 0.0144u"kg/m^3"
        @test uconvert(u"percent",0.5u"frac01") ≈ 50u"percent"

        # ratio names are dropped when combined with a unit of mass, and kept otherwise
        @test E5.unit2string(u"kgkg" * u"kg/m^3") == "kg m**-3"
        @test E5.unit2string(u"kgkg" * u"m/s") == "kg kg**-1 m s**-1"
        @test E5.string2unit("kg kg**-1 m s**-1") == u"kgkg" * u"m/s"
        @test E5.unit2string(u"frac01" * u"kgkg") == "kg kg**-1"
        @test E5.unit2string(u"frac01" * u"W/m^2") == "W m**-2"
        @test E5.unit2string(u"kg/m^3" / u"kgkg") == "kg m**-3"

        # ratios are not restricted to lie between 0 and 1
        @test ustrip(u"m2m2",3.5u"m2m2") == 3.5
    end

    @testset "Pressure-level table units" begin
        @test PressureVariable("pv").units == "K m**2 kg**-1 s**-1"
        @test PressureVariable("cc").units == "(0 - 1)"
        @test E5.string2unit(PressureVariable("pv").units) == u"K*m^2/kg/s"
        @test E5.string2unit(PressureVariable("cc").units) == u"frac01"
    end

    @testset "Add, overwrite and remove $vtype variables" for (vtype,VType,rmID,isID,fname) in (
        ("SingleCustom",  SingleVariable,  rmSingleID,  isSingleID,  "singlecustom.txt"),
        ("PressureCustom",PressureVariable,rmPressureID,isPressureID,"pressurecustom.txt"),
    )
        # the variable folder is deliberately different from the working directory
        mktempdir() do dir; mktempdir() do workdir; cd(workdir) do

            rows() = filter(l -> !isempty(l) && !startswith(l,"#"), readlines(joinpath(dir,fname)))
            ids()  = [first(split(row,',')) for row in rows()]
            input  = joinpath(workdir,"input.txt")
            writeinput(name,units) = write(input,
                "# $vtype\nzzz_new,$name,$units,false,false,false,long_new,zzz_new,missing,missing\n"
            )

            # two IDs where one is the ending of the other
            for ID in ("zzz_abt","bt")
                VType(ID=ID,name="Name $ID",units="K",path=dir,save=true)
            end
            @test ids() == ["zzz_abt","bt"]

            writeinput("New","K")
            addERA5Variables(input,path=dir)
            @test ids() == ["zzz_abt","bt","zzz_new"]
            @test rows()[end] == "zzz_new,New,K,false,false,false,long_new,zzz_new,missing,missing"

            # an existing ID is left alone unless overwrite=true
            writeinput("Changed","m")
            addERA5Variables(input,path=dir)
            @test ids() == ["zzz_abt","bt","zzz_new"]
            @test VType("zzz_new",path=dir).units == "K"

            addERA5Variables(input,path=dir,overwrite=true)
            evar = VType("zzz_new",path=dir)
            @test ids() == ["zzz_abt","bt","zzz_new"]
            @test evar.units == "m"
            @test evar.long == "long_new"
            @test startswith(evar.name,"Changed")

            rmID("bt",path=dir)
            @test ids() == ["zzz_abt","zzz_new"]
            @test !isID("bt",path=dir,throw=false)
            @test isID("zzz_abt",path=dir,throw=false)

            @test_throws ErrorException rmID("bt",path=dir,throw=true)

        end end end
    end

    @testset "Built-in variables cannot be removed" begin
        @test_throws ErrorException rm(SingleVariable("t2m"))
        @test_throws ErrorException rm(PressureVariable("t"))
    end

end
