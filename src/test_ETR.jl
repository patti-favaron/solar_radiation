using Dates
using CairoMakie

include("ETR.jl")
using .ETR

function main()
    
    file = "../reference_data/sorce.bin"
    open(file, "r") do f
        n_data = zeros(Int32,1)
        read!(f, @view n_data[1:1])
        num_data = n_data[1]
        println(num_data)
        t                = Vector{DateTime}(undef,num_data)
        year             = Vector{Int32}(undef,num_data)
        month            = Vector{Int32}(undef,num_data)
        day              = Vector{Int32}(undef,num_data)
        fraction_day     = Vector{Float32}(undef,num_data)
        irradiance       = Vector{Float32}(undef,num_data)
        irradiance_sigma = Vector{Float32}(undef,num_data)
        irradiance_1AU   = Vector{Float32}(undef,num_data)
        Ra               = Vector{Float32}(undef,num_data)
        Re               = Vector{Float32}(undef,num_data)
        Alpha            = Vector{Float32}(undef,num_data)
        read!(f, @view year[1:num_data])
        read!(f, month)
        read!(f, day)
        read!(f, fraction_day)
        read!(f, irradiance)
        read!(f, irradiance_sigma)
        read!(f, irradiance_1AU)
        t = [DateTime(year[i], month[i], day[i], 0, 0, 0) for i in 1:num_data]
        for i in 1:num_data
            t[i] += Second(Int(floor(fraction_day[i]*86400.0)))
        end
        lat = 0.
        lon = 0.
        for i in 1:num_data
            (ret_code, rRa, rAlpha, rRe) = Ra(t[i], lon, lat)
            Ra[i] = Float32(rRa)
            Re[i] = Float32(rRe)
            Alpha[i] = Float32(rAlpha)
        end
        open("sorce_test.csv", "w") do g
            println(g, "Date.Time,Ra.model,Ra.measure,Ra.diff")
            for i in 1:num_data
                println(g, "$(t[i]), $(Ra[i]), $(irradiance[i]), $(irradiance[i]-Ra[i])")
            end
        end
        # Generate error histogram
        err = irradiance .- Ra
        fig = Figure()
        hist(fig[1,1], err, bins=40, color=:blue, strokewidth=1, strokecolor=:black)
        save("../graphs/sorce_test_hist.png",fig)
        fig = Figure()
        fig, ax, plt = scatter(
            irradiance, Ra;
            axis=(; xlabel="Irradiance, measured (W/m2)", ylabel="Irradiance, modeled (W/m2)"),
            markersize=1.5,
            color=:black
        )
        save("../graphs/sorce_test_scatter.png",fig)

    end
    
end

main()
