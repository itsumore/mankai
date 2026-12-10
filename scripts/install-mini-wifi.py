import os
import subprocess
import asyncio
import sys
from pathlib import Path
from pymobiledevice3.lockdown import create_using_usbmux
from pymobiledevice3.services.installation_proxy import InstallationProxyService
from pymobiledevice3.services.dvt.instruments.dvt_provider import DvtProvider
from pymobiledevice3.services.dvt.instruments.process_control import ProcessControl
from pymobiledevice3.services.dvt.instruments.device_info import DeviceInfo

out = Path(__file__).resolve().parents[1] / 'build'
ipa = Path(sys.argv[1]) if len(sys.argv) == 2 else out / 'Mankai-0.10.1-iOS16.ipa'
bundle = 'app.mankai.iosmini62t7'

async def deploy():
    if len(sys.argv) > 2 or not ipa.is_file():
        raise SystemExit('Usage: python scripts/install-mini-wifi.py [path/to/Mankai.ipa]')
    device = os.environ.get('MANKAI_DEVICE_UDID') or subprocess.run(
        ['git', 'config', '--get', 'mankai.deviceUDID'], cwd=out.parent,
        capture_output=True, text=True, check=False).stdout.strip()
    if not device:
        raise SystemExit('Set MANKAI_DEVICE_UDID to the paired iPhone device identifier.')
    async with await create_using_usbmux(serial=device, connection_type='Network', autopair=False) as phone:
        assert phone.paired and phone.product_type == 'iPhone14,4' and phone.product_version == '16.0'
        async with InstallationProxyService(phone) as installer:
            before = await installer.get_apps(bundle_identifiers=[bundle])
            print('Before:', {k:a.get('CFBundleVersion') for k,a in before.items()}, flush=True)
            await installer.install_from_local(ipa)
            app = (await installer.get_apps(bundle_identifiers=[bundle]))[bundle]
            print('Installed:', app['CFBundleShortVersionString'], app['CFBundleVersion'], app['MinimumOSVersion'], flush=True)
        async with DvtProvider(phone) as dvt, ProcessControl(dvt) as pc, DeviceInfo(dvt) as info:
            pid = await pc.launch(bundle_id=bundle)
            print('PID:',pid,flush=True)
            await asyncio.sleep(8)
            assert await info.is_running_pid(pid), 'App exited after launch'
            print('Running:',await info.execname_for_pid(pid),flush=True)

asyncio.run(deploy())
