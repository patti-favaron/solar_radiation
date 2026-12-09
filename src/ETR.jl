# Extra-Terrestrial Radiation estimation
module ETR

using Dates

export TotalIrradiance
export ExtraRad

# Instantaneous extraterrestrial irradiance at actual orbital distance
function TotalIrradiance(
    tDateTime::Dates.DateTime,  # Time stamp (s since the Epoch, expressed respect to the "local" meridian)
    rLon::Float64,              # Longitude in degrees, positive eastwards
    rLat::Float64               # Latitude in degrees, positive northwards
) Tuple{
    Int,        # Return code (0 if OK)
    Float32     # Extraterrestrial insolation (W/m2)
}
    
    # Assume success (will falsify on failure)
    iRetCode = 0
    
    # Check input parameters
    if rLat <= -80.f0 || rLat >= 80.f0
        iRetCode = 1
        return (iRetCode, -9999.9f0)
    end
    if rLon <= -180.f0 || rLon > 180.f0
        iRetCode = 2
        return (iRetCode, -9999.9f0)
    end
    
    # Some useful definitions
    fuse             = floor(rLon / 15.0f0)
    rCentralMeridian = 15.0f0 * fuse
    rTimeShift       =  4.0f0 * 60.0f0 * (rLon - rCentralMeridian)
    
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
    rUTCHour = hour(tUTC) + minute(tUTC) / 60.0f0 + second(tUTC) / 3600.0f0
    rUTCDay  = rUTCHour / 24.0f0 + iDayOfYear
    
    # Absolute extraterrestrial radiation (source: Sandia Lab's formula;
    # the solar constant is given in Kopp and Lean 2011 paper)
    rB = 2.f0*pi*(rUTCDay - 1.0f0) / iDaysInYear
    rRho = 1.00011f0 + 0.034221f0*cos(rB) + 0.00128f0*sin(rB) + 0.000719f0*cos(2.0f0*rB) + 0.000077f0*sin(2.0f0*rB)
    rRa = 1360.8f0 * rRho
    
    # Leave
    return (iRetCode, rRa)
    
end

# Instantaneous extraterrestrial radiation (single-time-stamp version, inefficient, but
# easier to grasp)
function ExtraRad(
    tDateTime::Dates.DateTime,  # Time stamp (s since the Epoch, expressed respect to the "local" meridian)
    rLon::Float32,              # Longitude in degrees, positive eastwards
    rLat::Float32               # Latitude in degrees, positive northwards
) Tuple{
    Int,        # Return code (0 if OK)
    Float32,    # Extraterrestrial radiation estimate (W/m2)
    Float32,    # Solar elevation angle (degrees)
    Float32     # Extraterrestrial insolation (W/m2)
}
    
    # Assume success (will falsify on failure)
    iRetCode = 0
    
    # Check input parameters
    if rLat <= -80.f0 || rLat >= 80.f0
        iRetCode = 1
        return (iRetCode, -9999.9f0, -9999.9f0, -9999.9f0)
    end
    if rLon <= -180.f0 || rLon > 180.f0
        iRetCode = 2
        return (iRetCode, -9999.9f0, -9999.9f0, -9999.9f0)
    end
    
    # Some useful definitions
    fuse             = floor(rLon / 15.0f0)
    rCentralMeridian = 15.0f0 * fuse
    rTimeShift       =  4.0f0 * 60.0f0 * (rLon - rCentralMeridian)
    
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
    rUTCHour = hour(tUTC) + minute(tUTC) / 60.0f0 + second(tUTC) / 3600.0f0
    rUTCDay  = rUTCHour / 24.0f0 + iDayOfYear
    
    # Solar declination is expressed in radians for computation convenience
    rDeclination = (23.45f0 * pi/180.0f0) * sin(2.f0*pi*(284.0f0 + rUTCDay)/iDaysInYear)
    
    # Absolute extraterrestrial radiation (source: Sandia Lab's formula;
    # the solar constant is given in Kopp and Lean 2011 paper)
    rB = 2.f0*pi*(rUTCDay - 1.0f0) / iDaysInYear
    rRho = 1.00011f0 + 0.034221f0*cos(rB) + 0.00128f0*sin(rB) + 0.000719f0*cos(2.0f0*rB) + 0.000077f0*sin(2.0f0*rB)
    rRa = 1360.8f0 * rRho
    
    # >>> Correct for the local effect, that is, calculate the component of extraterrestrial radiation
    #     parallel to the local vertical <<<
    
    # Get local time, including its possibly non-zero sub-second part
    tLocal = tDateTime + Second(rTimeShift)
    rLocalTime = datetime2unix(tLocal)
    rLocalSubSecond = rLocalTime - floor(rLocalTime)
    
    # Fractional local hour
    rLocalHour = hour(tLocal) + minute(tLocal) / 60.0f0 + (second(tLocal) + rLocalSubSecond) / 3600.0f0
    
    # Local hour angle
    rOmega = 15.0f0 * (rLocalHour - 12.0f0) * pi/180.0f0
    
    # Compute the sine of solar elevation angle
    rPhi = rLat * pi/180.0f0
    rC = sin(rDeclination)*sin(rPhi) + cos(rDeclination)*cos(rPhi)*cos(rOmega)
    rElevAngle = asind(rC)
    
    # Compute the extraterrestrial radiation along the local vertical
    rRe = rRa * rC
    if(rRe < 0.0f0)
        rRe = 0.0f0
    end
    
    # Leave
    return (iRetCode, rRa, rElevAngle, rRe)
    
end # Re

end # Module ETR
