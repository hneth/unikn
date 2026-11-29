# Route all plotting to a throwaway device during tests
# (seecol()/usecol() draw to the current device; this avoids creating Rplots.pdf):

grDevices::pdf(tempfile())

# Requires withr in Suggests:
# withr::defer(grDevices::dev.off(), teardown_env())

# eof. 