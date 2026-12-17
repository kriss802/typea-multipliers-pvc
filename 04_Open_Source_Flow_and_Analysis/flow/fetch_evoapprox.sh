#!/bin/sh
# Downloads the EvoApproxLib 8-bit unsigned multipliers on the power-MAE Pareto front (MIT licence, not redistributed here).
# V. Mrazek et al., "EvoApprox8b", DATE 2017, doi:10.23919/DATE.2017.7926993
mkdir -p evoapprox
U=https://raw.githubusercontent.com/ehw-fit/evoapproxlib/master/multiplers/8x8_unsigned/pareto_pwr_mae
for c in 1JFF Y48 LM7 150Q 2AC 185Q FTA 13QR E9R; do curl -sfo evoapprox/mul8u_$c.v $U/mul8u_$c.v; done
curl -sfo evoapprox/README.md $U/README.md
curl -sfo evoapprox/LICENSE.md https://raw.githubusercontent.com/ehw-fit/evoapproxlib/master/LICENSE.md
