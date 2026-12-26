# C++20

Prioriza seguridad, comportamiento definido y compatibilidad con los contratos actuales. Usa enum class para estados, tipos de ancho fijo en protocolos y std::span para bytes prestados. Valida longitudes antes de indexar y rangos antes de desplazar o estrechar. Devuelve un resultado explícito cuando la entrada sea desconocida.

Usa clang-format del repositorio. Separa definiciones y limita cada archivo a una responsabilidad. La compilación trata las advertencias como errores. El análisis focalizado añade Wpedantic, Wshadow y Wformat=2. Revisa conversiones de signo y precisión al modificar adaptadores.

Consulta las [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines) para propiedad y concurrencia, [cppreference](https://en.cppreference.com/w/cpp) para semántica, [LLVM](https://llvm.org/docs/CodingStandards.html) y [Google](https://google.github.io/styleguide/cppguide.html) para legibilidad. El formato local prevalece en diferencias de estilo. Configura [clang-tidy](https://clang.llvm.org/extra/clang-tidy/) en la raíz.
