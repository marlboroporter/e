#pkgmgr=brew
install() {
    install_mac_native_prebuild
}

install_default_to_x86(){
    brew reinstall coursier/formulas/coursier  
    cs setup
    install bloop --only-prebuilt=true

}
install_mac_native_prebuild(){
    curl -fL https://github.com/coursier/coursier/releases/latest/download/cs-aarch64-apple-darwin.gz | gzip -d > cs
    chmod u+x ./cs
    ./cs setup
    rm -f ./cs
    cs install bloop --only-prebuilt=true
}
setenv="export PATH=\$HOME/Library/Application\ Support/Coursier/bin:\$PATH"

trust() {
    brew trust --formula coursier/formulas/coursier
    brew trust --formula virtuslab/scala-cli/scala-cli
}
