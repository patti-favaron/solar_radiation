# solar_radiation
This repository contains routines and documents related to solar radiation estimation and measurements assessment. I've made them publicly accessible, but, please notice the contents is still in a non-peer-reviewed state. My own primary purpose is to improve the effectiveness of my own meteorological processors.

If you want to use my code, data and text as part of an academic publication, please cite this repository by providing its full URL; anyway, you are doing this all at your own risk.

## Estimation modules

### Total irradiance

The total irradiance is estimated by function `TotalRad`, and as part of the extraterrestrial radiation estimating function `ExtraRad`, both in `src/ETR.jl` source. The procedure for generating comparison plots is part of `src/test_ETR.jl`.

## Reference data
Reference data used for assessing estimation formulae are stored directory

```
ref_data
```

in this directory.

Each original data file is accompanied by its "transformer", an individual program gathering from the file all the information relevant to the test, and writing it to a unique binary format described in the following sub-section. Transformers are just given in executable form: I've intentionally not published an executable, nor a binary compressed file. This is to prevent any potential problem due to different endianness or numeric format across various processors.

Users wishing to replicate my results may however compile the transformers on their own, provided a working installation of **gfortran** is available. Unless differently indicated in the subsections, the compilation command

```
gfortran -o <transformer_name> <transformer_name>.f90
```

is more than sufficient. The symbol `<transformer_name>` should be changed into the name of the actual transformer.

### Binary radiation data file format
The radiation data stored in reference files are all conserved in binary files whose structure is:
1. A 32 bit integer (`iNumData`) holding the number of data.
2. A vector of <iNumData> 32 bit integers (`ivYear`) representing the year.
3. A vector of <iNumData> 32 bit integers (`ivMonth`) representing the month.
4. A vector of <iNumData> 32 bit integers (`ivDay`) representing the day.
5. A vector of <iNumData> 32 bit reals (`rvFractionalDay`) representing the time within a day as a fraction of the total time since day begins to current time, respect to the total length of a day; the reference meaasurement unit is seconds.
6. A vector of <iNumData> 32 bit reals (`rvIrradiance`) containing measured irradiance values in Watt per square meter.
7. A vector of <iNumData> 32 bit reals (`rvIrradianceSigma`) containing the uncertainty associated to the measured irradiance in Watt per square meters.
8. A vector of <iNumData> 32 bit reals (`rvIrradiance1AU`) containing irradiance values in Watt per square meter, expressed at 1 astronomical unit instead of the actual distance of Earth from the Sun.

### Total irradiance
Total irradiance data come from the file

```
sorce_tsi_L3_c06h_20mar15.txt
```

(a copy of the SORCE Level 3 6-hours data set). The corresponding transformer is

```
sorce.f90
```
in the same directory.
