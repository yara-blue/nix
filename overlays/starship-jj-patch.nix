(final: prev: {
  starship-jj = prev.starship-jj.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ final.libgit2 ];
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.pkg-config ];
  });
})
