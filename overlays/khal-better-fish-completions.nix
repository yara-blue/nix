final: prev: {
  khal = prev.khal.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      cat >> $out/share/fish/vendor_completions.d/khal.fish <<'EOF'
      
      # Complete calendar names for khal new -a
      complete -c khal \
          -n "__fish_seen_subcommand_from new" \
          -x -s a -l calendar \
          -a "(khal printcalendars)" \
          -d "Calendar"

      # Also trigger completion for the ca alias
	  complete -c ca \
	      -f \
		  -a "(khal printcalendars)" \
		  -d "Calendar"
EOF
    '';
  });
}
