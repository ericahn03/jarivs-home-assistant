import platform

if __name__=='__main__':
    user_os = platform.system()
    print('User\'s OS: ' + user_os)
    if user_os == 'Darwin':
        from MacVersion.main import main as mac_main
        mac_main()
    elif user_os == 'Windows':
        from Windows.main import main as windows_main
        windows_main()
    else:
        print('unsupported os')