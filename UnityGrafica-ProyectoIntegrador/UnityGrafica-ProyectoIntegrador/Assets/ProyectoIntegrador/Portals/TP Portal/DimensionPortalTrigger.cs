using UnityEngine;
using UnityEngine.SceneManagement;

public class DimensionPortalTrigger : MonoBehaviour
{
    [Header("Dimension alternativa")]
    [SerializeField]
    private string destinationScene =
        "PL_06_AlternativeDimension";

    [SerializeField]
    private string spawnPointName =
        "DimensionSpawnPoint";

    [Header("Referencias")]
    [SerializeField] private Behaviour playerPostProcess;

    private bool isTeleporting;

    private void OnTriggerEnter(Collider other)
    {
        if (isTeleporting || !other.CompareTag("Player"))
            return;

        Scene destination =
            SceneManager.GetSceneByName(destinationScene);

        if (!destination.isLoaded)
        {
            Debug.LogWarning("La dimension no esta cargada.");
            return;
        }

        Transform spawnPoint = GetSpawnPoint(destination);

        if (spawnPoint == null)
        {
            Debug.LogError("No se encontro el SpawnPoint.");
            return;
        }

        isTeleporting = true;

        GameObject player = other.gameObject;
        Scene previousScene = player.scene;

        CharacterController controller =
            player.GetComponent<CharacterController>();

        if (controller != null)
            controller.enabled = false;

        SceneManager.MoveGameObjectToScene(
            player, destination
        );

        player.transform.SetPositionAndRotation(
            spawnPoint.position,
            spawnPoint.rotation
        );

        if (controller != null)
            controller.enabled = true;

        if (playerPostProcess != null)
            playerPostProcess.enabled = true;

        SceneManager.SetActiveScene(destination);

        DisablePreviewCameras(destination, player);

        SceneManager.UnloadSceneAsync(previousScene);
    }

    private Transform GetSpawnPoint(Scene scene)
    {
        foreach (GameObject root in scene.GetRootGameObjects())
        {
            Transform[] children =
                root.GetComponentsInChildren<Transform>(true);

            foreach (Transform child in children)
            {
                if (child.name == spawnPointName)
                    return child;
            }
        }

        return null;
    }

    private void DisablePreviewCameras(
        Scene scene, GameObject player)
    {
        foreach (GameObject root in scene.GetRootGameObjects())
        {
            Camera[] cameras =
                root.GetComponentsInChildren<Camera>(true);

            foreach (Camera cam in cameras)
            {
                if (cam.transform.IsChildOf(player.transform))
                    continue;

                cam.enabled = false;

                AudioListener listener =
                    cam.GetComponent<AudioListener>();

                if (listener != null)
                    listener.enabled = false;
            }
        }
    }
}
