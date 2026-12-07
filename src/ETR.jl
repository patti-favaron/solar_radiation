# Extra-Terrestrial Radiation estimation
module ETR

using Dates

export Ra

# Instantaneous extraterrestrial radiation (single-time-stamp version, inefficient, but
# easier to grasp)
function Ra(
    tDateTime::Dates.DateTime,  # Time stamp (s since the Epoch, expressed respect to the "local" meridian)
    rLon::Float64,              # Longitude in degrees, positive eastwards
    rLat::Float64               # Latitude in degrees, positive northwards
) Tuple{
    Int,        # Return code (0 if OK)
    Float64,    # Extraterrestrial radiation estimate (W/m2)
    Float64,    # Solar elevation angle (degrees)
    Float64     # Extraterrestrial insolation (W/m2)
}
    
    # Assume success (will falsify on failure)
    iRetCode = 0
    
    # Check input parameters
    if rLat <= -80. || rLat >= 80.
        iRetCode = 1
        return (iRetCode, -9999.9, -9999.9, -9999.9)
    end
    if rLon <= -180. || rLon > 180.
        iRetCode = 2
        return (iRetCode, -9999.9, -9999.9, -9999.9)
    end
    
    # Some useful definitions
    fuse             = floor(rLon / 15.0)
    rCentralMeridian = 15.0 * fuse
    rTimeShift       =  4.0 * 60.0 * (rLon - rCentralMeridian)
    
    # ********************************************************************************
    # * Extraterrestrial radiation normal to Sun light (depends on orbital distance) *
    # ********************************************************************************
    
    # UTC time
    tUTC = tDateTime - Hour(fuse)
    
    # Compute the day-of-year, counted from 1 upwards, and fractional time (used for orbital calculations)
    iDayOfYear = dayofyear(tUTC)
    if isleapyear(tUTC)
        iDaysInYear = 366
    else
        iDaysInYear = 365
    end
    rUTCHour = hour(tUTC) + minute(tUTC) / 60.0 + second(tUTC) / 3600.0
    rUTCDay  = rUTCHour / 24.0 + iDayOfYear
    
    # Solar declination is expressed in radians for computation convenience
    rDeclination = (23.45 * pi/180.0) * sin(2*pi*(284.0 + rUTCDay)/iDaysInYear)
    
    # Absolute extraterrestrial radiation (source: Sandia Lab's formula;
    # the solar constant is given in Kopp and Lean 2011 paper)
    rB = 2*pi*(rUTCDay - 1.0) / iDaysInYear
    rRho = 1.00011 + 0.034221*cos(rB) + 0.00128*sin(rB) + 0.000719*cos(2.0*rB) + 0.000077*sin(2.0*rB)
    rRa = 1360.8 * rRho
    
    # >>> Correct for the local effect, that is, calculate the component of extraterrestrial radiation
    #     parallel to the local vertical <<<
    
    # Get local time, including its possibly non-zero sub-second part
    tLocal = tDateTime + Second(rTimeShift)
    rLocalTime = datetime2unix(tLocal)
    rLocalSubSecond = rLocalTime - floor(rLocalTime)
    
    # Fractional local hour
    rLocalHour = hour(tLocal) + minute(tLocal) / 60.0 + (second(tLocal) + rLocalSubSecond) / 3600.0
    
    # Local hour angle
    rOmega = 15.0 * (rLocalHour - 12.0) * pi/180.0
    
    # Compute the sine of solar elevation angle
    rPhi = rLat * pi/180.0
    rC = sin(rDeclination)*sin(rPhi) + cos(rDeclination)*cos(rPhi)*cos(rOmega)
    rElevAngle = asind(rC)
    
    # Compute the extraterrestrial radiation along the local vertical
    rRe = rRa * rC
    if(rRe < 0.0)
        rRe = 0.0
    end
    
    # Leave
    return (iRetCode, rRa, rElevAngle, rRe)
    
end # Re

end # Module ETR
