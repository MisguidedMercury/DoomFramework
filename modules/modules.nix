{getFiles, ...}: {
  imports =
    getFiles ./system
    ++ getFiles ./users
    ++ getFiles ./hardware
    ++ getFiles ./network
    ++ getFiles ./security
    ++ getFiles ./desktop
    ++ getFiles ./virtualization
    ++ getFiles ./programs;
}
