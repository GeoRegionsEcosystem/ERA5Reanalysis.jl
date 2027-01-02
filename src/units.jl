"""
    ERA5Units

Dimensionless units that Unitful would otherwise cancel or lose, so that ratios keep their names:

- `kgkg`   : kg kg**-1
- `m3m3`   : m**3 m**-3
- `m2m2`   : m**2 m**-2
- `frac01` : (0 - 1)

Unitful does not check or enforce bounds on any of these units.

# How products of ratios are written

When units are written out as strings (e.g. for NetCDF attributes):

- `kgkg`, `m3m3` and `m2m2` are dropped when combined with a unit of mass:
  `kgkg * kg/m^3` is written `kg m**-3`
- They are kept otherwise.  In particular, a moisture flux at a single level (`q * u`) is written
  `kg kg**-1 m s**-1`
- `frac01` is dropped when combined with any other unit

A vertically integrated moisture flux (`q * u * dp / g`) should first be converted with
`uconvert(u"kg/m/s", flux)`, which is written `kg m**-1 s**-1`.
"""
module ERA5Units

    using Unitful

    @unit kgkg   "kg/kg"   KilogramPerKilogram         1 false
    @unit m3m3   "m³/m³"   CubicMetrePerCubicMetre     1 false
    @unit m2m2   "m²/m²"   SquareMetrePerSquareMetre   1 false
    @unit frac01 "(0 - 1)" FractionZeroToOne           1 false

end
