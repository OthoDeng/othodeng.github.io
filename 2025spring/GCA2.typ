#import "../book.typ": book-page
#import "/packages/preview/dvdtyp/1.0.1/dvd.typ": dvdtyp
#show: book-page.with(title: "GCA2")
#show: dvdtyp.with(title: "The 2nd GEOS-Chem Asia Meeting (GCA2) Quick notes", author: "Otto Deng")

Nanjing, 19–21 May 2025. These notes cover four model tutorials from the #link("https://geoschem.github.io/gca2-presentations.html")[meeting program].

= WRF-GC: regional air quality

WRF supplies the weather and transport on a regional grid. GEOS-Chem computes the chemistry, and HEMCO supplies emissions. For a pollution episode, check the simulated winds alongside the pollutant concentrations: a misplaced plume can reflect a transport error.

For WRF version 4, start in the configured source environment, with MPI and NetCDF available. From the WRF directory:

```sh
./configure
make -C chem install_registry
./compile em_real
```

Choose the distributed-memory option (`dmpar`). Check that the build produced `main/real.exe` and `main/wrf.exe`. The run has three stages:

+ Build and run WPS to prepare meteorological fields for the chosen domain and dates.
+ Match `namelist.input` to the WPS domain and run `real.exe`. Add chemical initial and boundary conditions with `mozbc`.
+ Check the emissions paths in `HEMCO_Config.rc`, then run `wrf.exe`. Check the first `wrfout` file for the expected time and chemical species.

#link("https://wrfgc.readthedocs.io/en/latest/preflight-checklist.html")[WRF-GC build and run checklist]

= GCHP: global transport at regional detail

GCHP distributes a global simulation across MPI processes. A C60 grid has six faces, each with $60 times 60$ cells. Stretching concentrates cells near a chosen longitude and latitude while keeping the domain global. With stretch factor 3, the resolution near the target is approximately C180.

To set up a run, build GCHP with a consistent compiler and MPI environment, create a run directory, and choose the grid and simulation dates. For a stretched grid, use a restart file on that same grid. Check the target location on a map before submitting a long run.

#link("https://gchp.readthedocs.io/en/stable/supplement/stretched-grid.html")[GCHP stretched-grid example]

= Adjoint: which emissions influence a receptor?

Choose one scalar quantity, such as mean surface PM2.5 in a city over one week. A forward run estimates that mean. The adjoint works backward through the simulation to estimate how the mean changes with emissions at each location and time.

For a small emission change $Delta E$, the predicted response is $Delta J approx (partial J / partial E) Delta E$. Check the sign and magnitude with a forward perturbation before using the sensitivity to assess emission controls.

= GEOS-Chem within CESM: chemistry in a climate experiment

In this configuration, CESM's atmospheric component transports tracers and supplies meteorological fields to GEOS-Chem. This lets a climate experiment follow changes in composition as atmospheric conditions evolve.

For an emissions experiment, use the same grid, chemistry and forcing in the control and perturbation cases. Change the selected emissions, then compare the same diagnostic over the same period. Record whether the meteorology was prescribed or allowed to evolve when interpreting the difference.
