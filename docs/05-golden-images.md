# 5. Golden images

**Goal:** a new session host built from your own versioned image.

## Steps

1. **Build a VM to customise**: Windows 11 multi-session + M365, `Standard_D2s_v5`, in its own resource group `rg-avdlab-images-uks`.
2. **Customise it**: install apps (e.g. 7-Zip, Notepad++), apply Windows updates, run any optimisation scripts.
3. **Do not join it to Entra ID or install the AVD agent.**
4. **Sysprep** inside the VM:

    ```
    C:\Windows\System32\Sysprep\sysprep.exe /generalize /oobe /shutdown
    ```

5. **Create an Azure Compute Gallery** `gal_avdlab_uks` and an image definition `win11-ms-m365`:
    - OS state **Generalized**, Security type **Trusted launch supported**, VM generation **Gen2**
6. **Capture** the VM into the gallery as version `1.0.0`.
7. **Add a session host** to your host pool using the gallery image.

## Automate it (lecture 5.3)

Create an **Azure VM Image Builder** template that starts from the marketplace image, runs a PowerShell customiser to install the same apps, and distributes to your gallery as version `1.1.0`.

## Image lifecycle (lecture 5.4)

1. Each month, build a new image version with updates.
2. Add new session hosts from the new version.
3. Drain the old hosts, wait for sessions to end, then delete them.

## Check it worked

The new session host shows **Available** and has your customisations installed.

## Teardown

Delete the build VM (the captured image remains). Deallocate session hosts.
