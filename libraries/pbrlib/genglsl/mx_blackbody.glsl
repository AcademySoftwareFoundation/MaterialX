void mx_blackbody(float temperatureKelvin, out vec3 colorValue)
{
    float xc, yc;
    float t, t2, t3, xc2, xc3;

    // Clamp to the range supported by the approximation.
    // Lower limit is near the Draper point (~798K), the minimum temperature for visible blackbody emission.
    // The Kang et al. (2002) xc polynomial is valid from 1000K, and extrapolates acceptably down to ~800K.
    temperatureKelvin = clamp(temperatureKelvin, 800.0, 25000.0);

    t = 1000.0 / temperatureKelvin;
    t2 = t * t;
    t3 = t * t * t;

    // Cubic spline approximation for Kelvin temperature to CIE xy chromaticity
    // (https://en.wikipedia.org/wiki/Planckian_locus#Approximation)
    // Kang et al. (2002): the same xc polynomial covers 1000K–4000K, so the
    // old 1667K lower clamp was unnecessarily conservative.
    if (temperatureKelvin < 4000.0) {  // 800K <= temperatureKelvin < 4000K
      xc = -0.2661239 * t3 - 0.2343580 * t2 + 0.8776956 * t + 0.179910;
    }
    else {  // 4000K <= temperatureKelvin <= 25000K
      xc = -3.0258469 * t3 + 2.1070379 * t2 + 0.2226347 * t + 0.240390;
    }
    xc2 = xc * xc;
    xc3 = xc * xc * xc;

    if (temperatureKelvin < 2222.0) {  // 800K <= temperatureKelvin < 2222K
      yc = -1.1063814 * xc3 - 1.34811020 * xc2 + 2.18555832 * xc - 0.20219683;
    }
    else if (temperatureKelvin < 4000.0) {  // 2222K <= temperatureKelvin < 4000K
      yc = -0.9549476 * xc3 - 1.37418593 * xc2 + 2.09137015 * xc - 0.16748867;
    }
    else {  // 4000K <= temperatureKelvin <= 25000K
      yc = 3.0817580 * xc3 - 5.87338670 * xc2 + 3.75112997 * xc - 0.37001483;
    }

    if (yc <= 0.0) {  // avoid division by zero
      colorValue = vec3(1.0);
      return;
    }

    vec3 XYZ = vec3(xc / yc, 1.0, (1.0 - xc - yc) / yc);

    // Bradford adaptation from the 6500 K Planckian white to D65. The constructor takes columns.
    const mat3 PLANCKIAN_TO_D65 = mat3( 0.9908867,   -0.009251505,  -0.001402845,
                                       -0.005770942,  1.0094988,     0.002842751,
                                       -0.003148232, -0.0004798232,  0.9701346);
    XYZ = mx_matrix_mul(PLANCKIAN_TO_D65, XYZ);

    colorValue = mx_matrix_mul($xyzToWorkingSpace, XYZ);
    colorValue = max(colorValue, vec3(0.0));
}
