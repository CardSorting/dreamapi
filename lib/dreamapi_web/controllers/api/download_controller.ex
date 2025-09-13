defmodule DreamapiWeb.Api.DownloadController do
  use DreamapiWeb, :controller

  alias Dreamapi.Models
  alias Dreamapi.Models.ModelFile

  action_fallback DreamapiWeb.FallbackController

  @doc """
  Downloads a model file by filename.
  """
  def download_file(conn, %{"filename" => filename}) do
    case Models.get_model_file_for_download(filename) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "File not found"})

      model_file ->
        # Record download attempt
        download_attrs = %{
          model_id: model_file.model.id,
          model_version_id: model_file.model_version.id,
          model_file_id: model_file.id,
          user_identifier: get_user_identifier(conn),
          user_agent: get_req_header(conn, "user-agent") |> List.first(),
          ip_address: get_client_ip(conn),
          download_type: "single_file",
          file_size: model_file.file_size,
          is_complete: false
        }

        # Start download tracking
        {:ok, download} = Models.record_download(download_attrs)

        # Stream the file
        conn
        |> put_resp_header("content-type", model_file.mime_type)
        |> put_resp_header("content-disposition", "attachment; filename=\"#{model_file.original_filename}\"")
        |> put_resp_header("content-length", "#{model_file.file_size}")
        |> put_resp_header("x-model-name", model_file.model.name)
        |> put_resp_header("x-model-version", model_file.model_version.version)
        |> stream_file(model_file.file_path, download.id)
    end
  end

  @doc """
  Downloads all files for a model version.
  """
  def download_model_version(conn, %{"model_slug" => slug, "version" => version}) do
    case Models.get_model_by_slug(slug) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "Model not found"})

      model ->
        case get_model_version_by_version(model, version) do
          nil ->
            conn
            |> put_status(:not_found)
            |> json(%{error: "Version not found"})

          model_version ->
            model_files = Models.list_model_files(model_version.id)
            
            if Enum.empty?(model_files) do
              conn
              |> put_status(:not_found)
              |> json(%{error: "No files found for this version"})
            else
              # Record download attempt
              download_attrs = %{
                model_id: model.id,
                model_version_id: model_version.id,
                user_identifier: get_user_identifier(conn),
                user_agent: get_req_header(conn, "user-agent") |> List.first(),
                ip_address: get_client_ip(conn),
                download_type: "all",
                file_size: model_version.model_size,
                is_complete: false
              }

              {:ok, download} = Models.record_download(download_attrs)

              # Create a zip file with all model files
              zip_filename = "#{model.slug}-#{version}.zip"
              
              conn
              |> put_resp_header("content-type", "application/zip")
              |> put_resp_header("content-disposition", "attachment; filename=\"#{zip_filename}\"")
              |> stream_zip_files(model_files, download.id)
            end
        end
    end
  end

  @doc """
  Gets download statistics for a model.
  """
  def download_stats(conn, %{"model_slug" => slug}) do
    case Models.get_model_by_slug(slug) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "Model not found"})

      model ->
        stats = Models.get_model_download_stats(model.id)
        total_downloads = Models.get_model_total_downloads(model.id)
        
        conn
        |> json(%{
          model_id: model.id,
          model_name: model.name,
          total_downloads: total_downloads,
          recent_stats: stats
        })
    end
  end

  @doc """
  Gets model file information.
  """
  def file_info(conn, %{"filename" => filename}) do
    case Models.get_model_file_for_download(filename) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "File not found"})

      model_file ->
        conn
        |> json(%{
          filename: model_file.filename,
          original_filename: model_file.original_filename,
          file_size: model_file.file_size,
          mime_type: model_file.mime_type,
          file_type: model_file.file_type,
          checksum: model_file.checksum,
          download_count: model_file.download_count,
          model_name: model_file.model.name,
          model_version: model_file.model_version.version,
          download_url: ModelFile.download_url(model_file)
        })
    end
  end

  # Private helper functions

  defp get_user_identifier(conn) do
    # Try to get user ID from session, fallback to IP
    case get_session(conn, :user_id) do
      nil -> get_client_ip(conn)
      user_id -> "user_#{user_id}"
    end
  end

  defp get_client_ip(conn) do
    case get_req_header(conn, "x-forwarded-for") do
      [ip | _] -> ip
      [] ->
        case get_req_header(conn, "x-real-ip") do
          [ip | _] -> ip
          [] -> to_string(:inet.ntoa(conn.remote_ip))
        end
    end
  end

  defp get_model_version_by_version(model, version) do
    Enum.find(model.model_versions, &(&1.version == version))
  end

  defp stream_file(conn, file_path, download_id) do
    case File.exists?(file_path) do
      true ->
        start_time = System.monotonic_time(:millisecond)
        
        conn
        |> send_chunked(200)
        |> stream_file_chunks(file_path, download_id, start_time)
        
      false ->
        # Update download as failed
        Models.record_download(%{
          id: download_id,
          is_complete: false,
          error_message: "File not found on disk"
        })
        
        conn
        |> put_status(:not_found)
        |> json(%{error: "File not found on disk"})
    end
  end

  defp stream_file_chunks(conn, file_path, download_id, start_time) do
    File.stream!(file_path, [], 8192)
    |> Enum.reduce_while(conn, fn chunk, conn ->
      case Plug.Conn.chunk(conn, chunk) do
        {:ok, conn} -> {:cont, conn}
        {:error, :closed} -> {:halt, conn}
      end
    end)
    |> finalize_download(download_id, start_time)
  end

  defp stream_zip_files(conn, model_files, download_id) do
    # This is a simplified implementation
    # In production, you'd want to use a proper zip library
    _start_time = System.monotonic_time(:millisecond)
    
    # For now, just return the first file
    # TODO: Implement proper zip creation
    primary_file = Enum.find(model_files, &(&1.is_primary)) || List.first(model_files)
    
    if primary_file do
      conn
      |> stream_file(primary_file.file_path, download_id)
    else
      conn
      |> put_status(:not_found)
      |> json(%{error: "No files to download"})
    end
  end

  defp finalize_download(conn, download_id, start_time) do
    end_time = System.monotonic_time(:millisecond)
    duration = end_time - start_time
    
    # Update download record
    Models.record_download(%{
      id: download_id,
      is_complete: true,
      download_duration: duration
    })
    
    # Increment file download count
    case Models.get_model_file!(download_id) do
      nil -> :ok
      model_file -> Models.increment_model_file_download_count(model_file.id)
    end
    
    conn
  end
end
