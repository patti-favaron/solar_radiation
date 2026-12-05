! Convert SORCE total solar irradiance 6h to binary form
program SORCE

    implicit none

    ! Locals
    integer, dimension(:), allocatable  :: ivYear
    integer, dimension(:), allocatable  :: ivMonth
    integer, dimension(:), allocatable  :: ivDay
    real, dimension(:), allocatable     :: rvFractionalDay
    real, dimension(:), allocatable     :: rvIrradiance1AU
    real, dimension(:), allocatable     :: rvIrradiance
    real, dimension(:), allocatable     :: rvIrradianceSigma
    integer                             :: iYear
    integer                             :: iMonth
    integer                             :: iDay
    real                                :: rFractionalDay
    real                                :: rIrradiance1AU
    real                                :: rIrradiance
    real                                :: rIrradianceSigma
    integer                             :: i
    integer                             :: j
    integer                             :: iErrCode
    integer                             :: iLUN
    integer                             :: iNumData
    integer                             :: iLinesToSkip
    character(len=150)                  :: sBuffer
    real                                :: rFill
    integer                             :: iFill
    
    ! Count header and data records
    iNumData     = 0
    iLinesToSkip = 0
    open(newunit=iLUN, file='sorce_tsi_L3_c06h_20mar15.txt', status='old', action='read')
    do
        read(iLUN, "(a)", iostat=iErrCode) sBuffer
        if(iErrCode /= 0) exit
        if(sBuffer(1:1) == ';') then
            iLinesToSkip = iLinesToSkip + 1
        else
            iNumData     = iNumData + 1
        end if
    end do
    rewind(iLUN)
    
    ! Reserve workspace and read data
    print *, iNumData, ' data read'
    allocate( &
        ivYear(iNumData), &
        ivMonth(iNumData), &
        ivDay(iNumData), &
        rvFractionalDay(iNumData), &
        rvIrradiance1AU(iNumData), &
        rvIrradiance(iNumData), &
        rvIrradianceSigma(iNumData) &
    )
    do i = 1, iLinesToSkip
        read(iLUN, "(a)", iostat=iErrCode) sBuffer
    end do
    j = 0
    do i = 1, iNumData
        read(iLUN, "(i4,2i2,f4.3,f12.3,f15.6,f7.4,f10.4,4e10.3,f10.4,4e10.3,i2)") &
            iYear, iMonth, iDay, rFractionalDay, &
            rFill, rFill, rFill, &
            rIrradiance1AU, &
            rFill, rFill, rFill, rFill, &
            rIrradiance, &
            rFill, rFill, rFill, &
            rIrradianceSigma, &
            iFill
        print *, rIrradiance, rIrradianceSigma, rIrradiance1AU
        if(rIrradiance > 0.) then
            j = j + 1
            ivYear(j)            = iYear
            ivMonth(j)           = iMonth
            ivDay(j)             = iDay
            rvFractionalDay(j)   = rFractionalDay
            rvIrradiance1AU(j)   = rIrradiance1AU
            rvIrradiance(j)      = rIrradiance
            rvIrradianceSigma(j) = rIrradianceSigma
        end if
    end do
    iNumData = j
    print *, iNumData, ' valid data found'
    close(iLUN)
    
    ! Write data to binary form
    open(newunit=iLUN, file='sorce.bin', status='unknown', access='stream')
    write(iLUN) iNumData
    write(iLUN) ivYear(1:iNumData)
    write(iLUN) ivMonth(1:iNumData)
    write(iLUN) ivDay(1:iNumData)
    write(iLUN) rvFractionalDay(1:iNumData)
    write(iLUN) rvIrradiance(1:iNumData)
    write(iLUN) rvIrradianceSigma(1:iNumData)
    write(iLUN) rvIrradiance1AU(1:iNumData)
    close(iLUN)
    
    ! Leave
    deallocate( &
        ivYear, &
        ivMonth, &
        ivDay, &
        rvFractionalDay, &
        rvIrradiance, &
        rvIrradianceSigma &
    )
    
    ! Leave
    print *, '*** End Job ***'
    
end program SORCE
