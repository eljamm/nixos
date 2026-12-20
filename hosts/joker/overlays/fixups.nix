{
  lib,
  config,
  pkgs,
  ...
}:

{
  nixpkgs.overlays = [
    # Make kitty not freeze when using PaperWM with multi-monitors
    # https://github.com/kovidgoyal/kitty/issues/3069
    (final: prev: {
      kitty = prev.kitty.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [
          ./patches/kitty/0002-revert-Wayland-suspend.patch
        ];
      });
    })
    (final: prev: {
      ctranslate2 = prev.ctranslate2.override {
        withCUDA = true;
        withCuDNN = true;
      };
    })
    (
      final: prev:
      let
        cuda = final.cudaPackages;

        cudaRoot = final.symlinkJoin {
          name = "voxtype-cuda-root";
          paths = [
            cuda.cuda_nvcc
            cuda.cuda_cudart
            cuda.cuda_crt
            cuda.cccl
            (final.lib.getOutput "include" cuda.libcublas)
            (final.lib.getOutput "lib" cuda.libcublas)
          ];
        };
      in
      {
        voxtype = prev.voxtype.overrideAttrs (oldAttrs: {
          version = "1.3.2";

          src = final.fetchFromGitHub {
            owner = "peteonrails";
            repo = "voxtype";
            tag = "v${oldAttrs.version}";
            hash = "sha256-PtnVXhyOqUb11bmpwGBY9l5e3fDbkPQfDr7/lHaplZ0=";
          };

          cargoHash = "sha256-M4RwhRlXdhNcwVpeRBTFNh2SXtq7th6WyR49QK+r91k=";

          cargoBuildFeatures = (oldAttrs.cargoBuildFeatures or [ ]) ++ [ "gpu-cuda" ];
          cargoCheckFeatures = (oldAttrs.cargoCheckFeatures or [ ]) ++ [ "gpu-cuda" ];

          nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [
            final.autoAddDriverRunpath
            cuda.cuda_nvcc
          ];

          buildInputs = (oldAttrs.buildInputs or [ ]) ++ [
            cuda.cuda_cudart
            cuda.cccl
            cuda.libcublas
            cuda.cuda_culibos
          ];

          env = (oldAttrs.env or { }) // {
            CUDAToolkit_ROOT = "${cudaRoot}";
            CMAKE_CUDA_ARCHITECTURES = "86";
            NIX_LDFLAGS = "-L${cuda.cuda_cudart}/lib/stubs";
          };

          nativeCheckInputs = (oldAttrs.nativeCheckInputs or [ ]) ++ [
            final.curl
            final.python3
            final.which
            final.dbus
          ];

          doInstallCheck = false; # missing libcuda.so.1
        });
      }
    )
    (final: prev: {
      aseprite = prev.aseprite.override {
        clangStdenv = final.ccacheStdenv.override { stdenv = final.clangStdenv; };
      };
    })
    (final: prev: {
      # TODO: remove after this is merged
      # https://github.com/NixOS/nixpkgs/pull/561616
      ki = prev.ki.overrideAttrs (oldAttrs: {
        postPatch = oldAttrs.postPatch or "" + ''
          substituteInPlace ki/__init__.py \
            --replace-fail "F.gitd(remote_repo)" "str(F.gitd(remote_repo))"
        '';
      });
    })
    (final: prev: {
      mutter = prev.mutter.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./patches/mutter-guard-against-null-toplevel_window.patch ];
      });
    })
  ];
}
