all: firth


firth-kernel:
	sf build.f

firth: firth-kernel
	./firth-kernel 's" extended.f" run'

.PHONY: clean
clean:
	rm firth-kernel firth
